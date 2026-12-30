-- Migration 002: Server-side discovery pagination, Realtime chat/matches, inbox & unread counts.
begin;

-- 1. Schema additions (backwards-compatible with 001_init.sql)
alter table public.lf_profiles
  add column if not exists last_active_at timestamptz not null default now();

alter table public.lf_matches
  add column if not exists created_at timestamptz not null default now();

alter table public.lf_messages
  add column if not exists read_at timestamptz;

-- 2. Indexes for new queries
-- Accelerates server-side filtering by mode, age range, and recency in lf_discover.
create index if not exists lf_profiles_discover_idx
  on public.lf_profiles (mode, age, last_active_at desc);

-- Accelerates case-insensitive same-city filtering and scoring in lf_discover.
create index if not exists lf_profiles_city_idx
  on public.lf_profiles (lower(trim(city)));

-- Accelerates resetSkipped() and has_skipped checks on actor's 'pass' decisions.
create index if not exists lf_decisions_actor_choice_idx
  on public.lf_decisions (actor, choice);

-- PK on lf_matches is (a, b); this reverse index accelerates lookups where current user is column b.
create index if not exists lf_matches_b_idx
  on public.lf_matches (b, a);

-- Accelerates cursor-based conversation pagination in both directions (sender/recipient pair).
create index if not exists lf_messages_conv_created_idx
  on public.lf_messages (
    least(sender, recipient),
    greatest(sender, recipient),
    created_at desc,
    id desc
  );

-- Partial index for fast unread counts in lf_inbox and fast updates in lf_mark_read.
create index if not exists lf_messages_unread_idx
  on public.lf_messages (recipient, sender, created_at desc)
  where read_at is null;

-- 3. RLS & column-level grants for marking messages read
grant update (read_at) on public.lf_messages to authenticated;

drop policy if exists messages_mark_read on public.lf_messages;
create policy messages_mark_read
  on public.lf_messages
  for update
  to authenticated
  using (recipient = auth.uid())
  with check (recipient = auth.uid());

-- 4. Block-check hook prepared for Phase 3 (replaced when lf_blocks is added)
create or replace function public.lf_is_blocked(u1 uuid, u2 uuid)
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
  select false;
$$;

-- 5. Update last_active_at for the current user
create or replace function public.lf_touch_active()
returns void
language sql
volatile
security invoker
set search_path = ''
as $$
  update public.lf_profiles
  set last_active_at = now()
  where id = auth.uid();
$$;

-- 6. Server-side filtered, scored, and cursor-paginated discovery RPC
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
security invoker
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
      (select jsonb_agg(to_jsonb(t.p) order by t.rn) from trimmed t where t.rn <= v_limit),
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

-- 7. Inbox RPC returning each match with peer profile, last message, and unread count
create or replace function public.lf_inbox()
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  with my_matches as (
    select
      case when m.a = auth.uid() then m.b else m.a end as peer_id,
      m.created_at as matched_at
    from public.lf_matches m
    where auth.uid() in (m.a, m.b)
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'peer', to_jsonb(p),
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

-- 8. Mark all incoming messages from a peer as read
create or replace function public.lf_mark_read(p_peer uuid)
returns void
language sql
volatile
security invoker
set search_path = ''
as $$
  update public.lf_messages
  set read_at = now()
  where recipient = auth.uid()
    and sender = p_peer
    and read_at is null;
$$;

revoke all on function
  public.lf_is_blocked(uuid, uuid),
  public.lf_touch_active(),
  public.lf_discover(text, integer, integer, text, integer, jsonb),
  public.lf_inbox(),
  public.lf_mark_read(uuid)
from public, anon;

grant execute on function
  public.lf_is_blocked(uuid, uuid),
  public.lf_touch_active(),
  public.lf_discover(text, integer, integer, text, integer, jsonb),
  public.lf_inbox(),
  public.lf_mark_read(uuid)
to authenticated;

-- 9. Enable Supabase Realtime on lf_messages and lf_matches (RLS enforced automatically)
do $$
begin
  alter publication supabase_realtime add table public.lf_messages;
exception
  when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.lf_matches;
exception
  when duplicate_object then null;
end $$;

commit;
