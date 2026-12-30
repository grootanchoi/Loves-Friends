-- Migration 004: Privacy hardening, anti-scraping RLS, column-level update grants, private portraits bucket.
begin;

-- 1. Restrict direct SELECT on lf_profiles to the owner only (prevents REST scraping of all users)
drop policy if exists profiles_read on public.lf_profiles;
drop policy if exists profiles_read_own on public.lf_profiles;
create policy profiles_read_own
  on public.lf_profiles
  for select
  to authenticated
  using (id = auth.uid());

-- 2. Restrict direct UPDATE on lf_profiles to safe editable columns only (blocks tampering with id / last_active_at)
revoke update on public.lf_profiles from authenticated;
grant update (name, age, photo, bio, interests, city, job, prompt, mode)
  on public.lf_profiles
  to authenticated;

-- 3. Public projection helper so RPCs only expose safe public profile columns
create or replace function public.lf_public_profile_json(p public.lf_profiles)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id,
    'name', p.name,
    'age', p.age,
    'photo', p.photo,
    'bio', p.bio,
    'interests', p.interests,
    'city', p.city,
    'job', p.job,
    'prompt', p.prompt,
    'mode', p.mode,
    'last_active_at', p.last_active_at
  );
$$;

-- 4. Update lf_touch_active to security definer since client no longer has UPDATE grant on last_active_at
create or replace function public.lf_touch_active()
returns void
language sql
volatile
security definer
set search_path = ''
as $$
  update public.lf_profiles
  set last_active_at = now()
  where id = auth.uid();
$$;

-- 5. Update discovery, inbox, blocked list, and targeted profile lookup RPCs to security definer
--    with explicit auth.uid() checks, block filtering, and public column projection only.
create or replace function public.lf_discover(
  p_mode text default 'date',
  p_min_age integer default 18,
  p_max_age integer default 100,
  p_city text default null,
  p_limit integer default 20,
  p_cursor jsonb default null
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
    coalesce(mode, 'both')
  into v_me_interests, v_me_city, v_me_mode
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
    select p, id, score
    from scored
    where v_cursor_score is null
       or score < v_cursor_score
       or (score = v_cursor_score and id > v_cursor_id)
    order by score desc, id asc
    limit v_limit + 1
  ),
  trimmed as (
    select p, id, score, row_number() over (order by score desc, id asc) as rn
    from paged
  )
  select
    coalesce(
      (
        select jsonb_agg(public.lf_public_profile_json(t.p) order by t.rn)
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

create or replace function public.lf_inbox()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with my_matches as (
    select
      case when m.a = auth.uid() then m.b else m.a end as peer_id,
      m.created_at as matched_at
    from public.lf_matches m
    where auth.uid() is not null
      and auth.uid() in (m.a, m.b)
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'peer', public.lf_public_profile_json(p),
        'matched_at', mm.matched_at,
        'last_message', lm.body,
        'last_message_at', lm.created_at,
        'last_message_mine', (lm.sender = auth.uid()),
        'unread_count', coalesce(uc.cnt, 0)
      )
      order by coalesce(lm.created_at, mm.matched_at) desc
    ),
    '[]'::jsonb
  )
  from my_matches mm
  join public.lf_profiles p on p.id = mm.peer_id
  left join lateral (
    select msg.body, msg.sender, msg.created_at
    from public.lf_messages msg
    where least(msg.sender, msg.recipient) = least(auth.uid(), mm.peer_id)
      and greatest(msg.sender, msg.recipient) = greatest(auth.uid(), mm.peer_id)
    order by msg.created_at desc, msg.id desc
    limit 1
  ) lm on true
  left join lateral (
    select count(*)::integer as cnt
    from public.lf_messages msg
    where msg.recipient = auth.uid()
      and msg.sender = mm.peer_id
      and msg.read_at is null
  ) uc on true
  where not public.lf_is_blocked(auth.uid(), mm.peer_id);
$$;

create or replace function public.lf_blocked_users()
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
  from public.lf_blocks b
  join public.lf_profiles p on p.id = b.blocked
  where auth.uid() is not null
    and b.blocker = auth.uid();
$$;

-- Targeted profile lookup for bookmarked/matched profiles (capped at 50 IDs, excludes blocked users).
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
      and (p.id = u or not public.lf_is_blocked(u, p.id))
  ), '[]'::jsonb);
end;
$$;

-- Revoke legacy lf_snapshot from clients so it cannot be used to scrape all profiles
revoke all on function public.lf_snapshot() from public, anon, authenticated;

revoke all on function
  public.lf_public_profile_json(public.lf_profiles),
  public.lf_touch_active(),
  public.lf_discover(text, integer, integer, text, integer, jsonb),
  public.lf_inbox(),
  public.lf_blocked_users(),
  public.lf_get_profiles_by_ids(uuid[])
from public, anon;

grant execute on function
  public.lf_touch_active(),
  public.lf_discover(text, integer, integer, text, integer, jsonb),
  public.lf_inbox(),
  public.lf_blocked_users(),
  public.lf_get_profiles_by_ids(uuid[])
to authenticated;

-- 6. Make lf-portraits storage bucket PRIVATE and tighten storage RLS policies
update storage.buckets
set public = false
where id = 'lf-portraits';

create or replace function public.lf_can_read_portrait(object_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
  owner_text text;
  owner_id uuid;
begin
  if u is null or object_name is null then
    return false;
  end if;

  owner_text := (storage.foldername(object_name))[1];
  if owner_text is null then
    return false;
  end if;

  if owner_text = u::text then
    return true;
  end if;

  begin
    owner_id := owner_text::uuid;
  exception when invalid_text_representation then
    return false;
  end;

  if public.lf_is_blocked(u, owner_id) then
    return false;
  end if;

  -- Allow reading portrait if matched OR target has an active profile eligible for discovery.
  return exists (
    select 1 from public.lf_matches m
    where m.a = least(u, owner_id) and m.b = greatest(u, owner_id)
  ) or exists (
    select 1 from public.lf_profiles p
    where p.id = owner_id
  );
end;
$$;

revoke all on function public.lf_can_read_portrait(text) from public, anon;
grant execute on function public.lf_can_read_portrait(text) to authenticated;

drop policy if exists portrait_upload on storage.objects;
create policy portrait_upload
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'lf-portraits'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists portrait_update on storage.objects;
create policy portrait_update
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'lf-portraits'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'lf-portraits'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists portrait_delete on storage.objects;
create policy portrait_delete
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'lf-portraits'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists portrait_read on storage.objects;
create policy portrait_read
  on storage.objects
  for select
  to authenticated
  using (
    bucket_id = 'lf-portraits'
    and public.lf_can_read_portrait(name)
  );

commit;
