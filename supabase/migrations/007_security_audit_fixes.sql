-- Migration 007: Independent security audit fixes.
-- Fixes:
--   1. Drop ambiguous 6-arg overload of lf_discover (keep only 7-arg version).
--   2. Restrict lf_get_profiles_by_ids to self, matched, or bookmarked users only (blocks UUID probing).
--   3. Prevent cross-user portrait path spoofing in lf_profiles.photo.
--   4. Prevent bookmarking blocked users in lf_bookmarks policy.
--   5. Filter age in lf_discover dynamically from birth_date instead of potentially stale age column.
begin;

-- 1. Remove legacy 6-parameter overload of lf_discover so RPC resolution is never ambiguous
drop function if exists public.lf_discover(text, integer, integer, text, integer, jsonb);

-- 2. Restrict lf_get_profiles_by_ids so an attacker cannot probe arbitrary user UUIDs
create or replace function public.lf_get_profiles_by_ids(p_ids uuid[])
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
begin
  if u is null then
    raise exception 'Authentication required';
  end if;

  if p_ids is null or cardinality(p_ids) = 0 then
    return '[]'::jsonb;
  end if;

  return coalesce((
    select jsonb_agg(public.lf_public_profile_json(p))
    from public.lf_profiles p
    where p.id = any(p_ids[1:50])
      and (
        p.id = u
        or (
          not public.lf_is_blocked(u, p.id)
          and (
            exists (
              select 1 from public.lf_matches m
              where m.a = least(u, p.id) and m.b = greatest(u, p.id)
            )
            or exists (
              select 1 from public.lf_bookmarks b
              where b.owner = u and b.target = p.id
            )
          )
        )
      )
  ), '[]'::jsonb);
end;
$$;

-- 3. Prevent a user from setting their profile photo to another user's private storage path
create or replace function public.lf_validate_profile_photo()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.photo is null or new.photo = '' then
    return new;
  end if;

  -- Allow owned private storage paths (<uid>/...), local demo assets, or legacy https URLs
  if new.photo like (new.id::text || '/%')
     or new.photo like 'assets/%'
     or new.photo like 'https://%' then
    return new;
  end if;

  raise exception 'INVALID_PHOTO_PATH' using errcode = '42501';
end;
$$;

drop trigger if exists trg_lf_profiles_validate_photo on public.lf_profiles;
create trigger trg_lf_profiles_validate_photo
  before insert or update of photo on public.lf_profiles
  for each row
  execute function public.lf_validate_profile_photo();

-- 4. Tighten lf_bookmarks policy so blocked users cannot be bookmarked
drop policy if exists bookmarks_own on public.lf_bookmarks;
create policy bookmarks_own
  on public.lf_bookmarks
  for all
  to authenticated
  using (owner = auth.uid())
  with check (
    owner = auth.uid()
    and owner <> target
    and not public.lf_is_blocked(owner, target)
  );

-- 5. Update lf_discover to filter age dynamically from birth_date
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
      and extract(year from age(current_date, p.birth_date))::integer between v_min_age and v_max_age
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
  public.lf_get_profiles_by_ids(uuid[]),
  public.lf_validate_profile_photo(),
  public.lf_discover(text, integer, integer, text, integer, jsonb, integer)
from public, anon;

grant execute on function
  public.lf_get_profiles_by_ids(uuid[]),
  public.lf_discover(text, integer, integer, text, integer, jsonb, integer)
to authenticated;

commit;
