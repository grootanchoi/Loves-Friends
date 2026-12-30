-- Migration 006: Push devices, notification preferences, server-side bookmarks & filters, and PostGIS approximate distance.
begin;

-- 1. Enable PostGIS for server-side approximate distance calculation
create extension if not exists postgis with schema extensions;

-- 2. Push notification device tokens (owner-only RLS)
create table if not exists public.lf_devices (
  user_id uuid not null references public.lf_profiles on delete cascade,
  token text not null check (length(trim(token)) between 10 and 4096),
  platform text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now(),
  primary key (user_id, token)
);

alter table public.lf_devices enable row level security;
revoke all on public.lf_devices from anon, authenticated;
grant select, insert, update, delete on public.lf_devices to authenticated;

drop policy if exists devices_own on public.lf_devices;
create policy devices_own
  on public.lf_devices
  for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- 3. Per-user notification preferences (owner-only RLS)
create table if not exists public.lf_notification_settings (
  user_id uuid primary key references public.lf_profiles on delete cascade,
  notify_matches boolean not null default true,
  notify_messages boolean not null default true,
  hide_message_preview boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.lf_notification_settings enable row level security;
revoke all on public.lf_notification_settings from anon, authenticated;
grant select, insert, update on public.lf_notification_settings to authenticated;

drop policy if exists notification_settings_own on public.lf_notification_settings;
create policy notification_settings_own
  on public.lf_notification_settings
  for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- 4. Online bookmarks table (owner-only RLS)
create table if not exists public.lf_bookmarks (
  owner uuid not null references public.lf_profiles on delete cascade,
  target uuid not null references public.lf_profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (owner, target),
  check (owner <> target)
);

alter table public.lf_bookmarks enable row level security;
revoke all on public.lf_bookmarks from anon, authenticated;
grant select, insert, delete on public.lf_bookmarks to authenticated;

drop policy if exists bookmarks_own on public.lf_bookmarks;
create policy bookmarks_own
  on public.lf_bookmarks
  for all
  to authenticated
  using (owner = auth.uid())
  with check (owner = auth.uid() and owner <> target);

create or replace function public.lf_saved_profiles()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(public.lf_public_profile_json(p) order by b.created_at desc),
    '[]'::jsonb
  )
  from public.lf_bookmarks b
  join public.lf_profiles p on p.id = b.target
  where auth.uid() is not null
    and b.owner = auth.uid()
    and not public.lf_is_blocked(auth.uid(), p.id);
$$;

-- 5. Server-synced discovery filters (owner-only RLS)
create table if not exists public.lf_user_filters (
  user_id uuid primary key references public.lf_profiles on delete cascade,
  friendship boolean not null default false,
  min_age integer not null default 18 check (min_age between 18 and 100),
  max_age integer not null default 100 check (max_age between 18 and 100 and max_age >= min_age),
  same_city boolean not null default false,
  max_distance_km integer check (max_distance_km is null or max_distance_km between 5 and 500),
  updated_at timestamptz not null default now()
);

alter table public.lf_user_filters enable row level security;
revoke all on public.lf_user_filters from anon, authenticated;
grant select, insert, update on public.lf_user_filters to authenticated;

drop policy if exists user_filters_own on public.lf_user_filters;
create policy user_filters_own
  on public.lf_user_filters
  for all
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

-- 6. Approximate location column (~1 km precision) + GiST index.
--    Clients CANNOT update or read approx_location directly; updates go through lf_update_approx_location,
--    and only rounded integer distance (km) is returned in lf_discover.
alter table public.lf_profiles
  add column if not exists approx_location extensions.geography(Point, 4326);

create index if not exists lf_profiles_approx_location_idx
  on public.lf_profiles using gist (approx_location);

create or replace function public.lf_update_approx_location(
  p_lat double precision,
  p_lng double precision
)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
  v_lat double precision;
  v_lng double precision;
begin
  if u is null then
    raise exception 'Authentication required';
  end if;
  if p_lat is null or p_lng is null or p_lat < -90 or p_lat > 90 or p_lng < -180 or p_lng > 180 then
    raise exception 'Invalid coordinates';
  end if;

  -- Round coordinates to 2 decimal places (~1.1 km) to protect exact user location.
  v_lat := round(p_lat::numeric, 2)::double precision;
  v_lng := round(p_lng::numeric, 2)::double precision;

  update public.lf_profiles
  set approx_location = extensions.st_setsrid(extensions.st_makepoint(v_lng, v_lat), 4326)::extensions.geography
  where id = u;
end;
$$;

-- Update lf_discover to optionally filter by max_distance_km and return server-computed integer km (never raw coords)
create or replace function public.lf_discover(
  p_mode text default 'date',
  p_min_age integer default 18,
  p_max_age integer default 100,
  p_city text default null,
  p_limit integer default 20,
  p_cursor jsonb default null,
  p_max_distance_km integer default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
  v_mode text := case when p_mode in ('friend', 'date') then p_mode else 'date' end;
  v_min_age integer := greatest(18, coalesce(p_min_age, 18));
  v_max_age integer := least(100, greatest(v_min_age, coalesce(p_max_age, 100)));
  v_city text := nullif(lower(trim(coalesce(p_city, ''))), '');
  v_limit integer := least(50, greatest(1, coalesce(p_limit, 20)));
  v_cursor_score integer := case when p_cursor ? 'score' then (p_cursor->>'score')::integer else null end;
  v_cursor_id uuid := case when p_cursor ? 'id' then (p_cursor->>'id')::uuid else null end;
  v_me_interests text[] := '{}';
  v_me_city text := '';
  v_me_mode text := 'both';
  v_me_loc extensions.geography;
  v_items jsonb;
  v_next_cursor jsonb;
  v_has_more boolean := false;
  v_has_skipped boolean := false;
begin
  if u is null then
    raise exception 'Authentication required';
  end if;

  select
    coalesce(interests, '{}'),
    lower(trim(coalesce(city, ''))),
    coalesce(mode, 'both'),
    approx_location
  into v_me_interests, v_me_city, v_me_mode, v_me_loc
  from public.lf_profiles
  where id = u;

  select exists(
    select 1
    from public.lf_decisions
    where actor = u and choice = 'pass'
  ) into v_has_skipped;

  with scored as (
    select
      p,
      p.id,
      case
        when v_me_loc is not null and p.approx_location is not null
        then greatest(1, round(extensions.st_distance(v_me_loc, p.approx_location) / 1000.0)::integer)
        else null
      end as distance_km,
      (
        coalesce((
          select count(*)::integer * 15
          from unnest(p.interests) as i
          where i = any(v_me_interests)
        ), 0)
        + case when v_me_city <> '' and lower(trim(p.city)) = v_me_city then 20 else 0 end
        + case
            when p.last_active_at >= now() - interval '24 hours' then 15
            when p.last_active_at >= now() - interval '7 days' then 8
            else 0
          end
        + (abs(hashtextextended(u::text || ':' || p.id::text || ':' || current_date::text, 0)) % 17)::integer
      ) as score
    from public.lf_profiles p
    where p.id <> u
      and p.age between v_min_age and v_max_age
      and (v_city is null or lower(trim(p.city)) = v_city)
      and p.mode in ('both', v_mode)
      and (v_me_mode = 'both' or p.mode = 'both' or p.mode = v_me_mode)
      and (
        p_max_distance_km is null
        or v_me_loc is null
        or (
          p.approx_location is not null
          and extensions.st_dwithin(v_me_loc, p.approx_location, p_max_distance_km * 1000.0)
        )
      )
      and not exists (
        select 1 from public.lf_decisions d
        where d.actor = u and d.target = p.id
      )
      and not exists (
        select 1 from public.lf_matches m
        where m.a = least(u, p.id) and m.b = greatest(u, p.id)
      )
      and not public.lf_is_blocked(u, p.id)
  ),
  paged as (
    select p, id, score, distance_km
    from scored
    where v_cursor_score is null
       or score < v_cursor_score
       or (score = v_cursor_score and id > v_cursor_id)
    order by score desc, id asc
    limit v_limit + 1
  ),
  trimmed as (
    select p, id, score, distance_km, row_number() over (order by score desc, id asc) as rn
    from paged
  )
  select
    coalesce(
      (
        select jsonb_agg(
          public.lf_public_profile_json(t.p) || case
            when t.distance_km is not null then jsonb_build_object('km', t.distance_km)
            else '{}'::jsonb
          end
          order by t.rn
        )
        from trimmed t
        where t.rn <= v_limit
      ),
      '[]'::jsonb
    ),
    (select count(*) > v_limit from trimmed),
    (
      select jsonb_build_object('score', t.score, 'id', t.id)
      from trimmed t
      where t.rn = v_limit
    )
  into v_items, v_has_more, v_next_cursor;

  if not v_has_more then
    v_next_cursor := null;
  end if;

  return jsonb_build_object(
    'items', v_items,
    'next_cursor', v_next_cursor,
    'has_more', v_has_more,
    'has_skipped', v_has_skipped
  );
end;
$$;

revoke all on function
  public.lf_saved_profiles(),
  public.lf_update_approx_location(double precision, double precision),
  public.lf_discover(text, integer, integer, text, integer, jsonb, integer)
from public, anon;

grant execute on function
  public.lf_saved_profiles(),
  public.lf_update_approx_location(double precision, double precision),
  public.lf_discover(text, integer, integer, text, integer, jsonb, integer)
to authenticated;

commit;
