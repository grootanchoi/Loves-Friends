-- Migration 003: Block, Report, Unmatch, and DB-level Rate Limiting.
begin;

-- 1. Blocking table & RLS
create table if not exists public.lf_blocks (
  blocker uuid not null references public.lf_profiles on delete cascade,
  blocked uuid not null references public.lf_profiles on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker, blocked),
  check (blocker <> blocked)
);

-- Reverse index so checking whether target blocked current user is fast.
create index if not exists lf_blocks_blocked_idx
  on public.lf_blocks (blocked, blocker);

alter table public.lf_blocks enable row level security;
revoke all on public.lf_blocks from anon, authenticated;
grant select, insert, delete on public.lf_blocks to authenticated;

drop policy if exists blocks_read on public.lf_blocks;
create policy blocks_read
  on public.lf_blocks
  for select
  to authenticated
  using (blocker = auth.uid());

drop policy if exists blocks_insert on public.lf_blocks;
create policy blocks_insert
  on public.lf_blocks
  for insert
  to authenticated
  with check (blocker = auth.uid() and blocker <> blocked);

drop policy if exists blocks_delete on public.lf_blocks;
create policy blocks_delete
  on public.lf_blocks
  for delete
  to authenticated
  using (blocker = auth.uid());

-- Replace lf_is_blocked hook from 002 with real bidirectional block check.
-- Uses security definer so user A cannot read B's block list directly, yet queries hide both directions.
create or replace function public.lf_is_blocked(u1 uuid, u2 uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.lf_blocks b
    where (b.blocker = u1 and b.blocked = u2)
       or (b.blocker = u2 and b.blocked = u1)
  );
$$;

-- Update messages_send policy to also prevent messaging across a block.
drop policy if exists messages_send on public.lf_messages;
create policy messages_send
  on public.lf_messages
  for insert
  to authenticated
  with check (
    sender = auth.uid()
    and not public.lf_is_blocked(sender, recipient)
    and exists (
      select 1
      from public.lf_matches
      where a = least(sender, recipient)
        and b = greatest(sender, recipient)
    )
  );

-- 2. Reporting enum, table & RLS (insert-only for regular users)
do $$
begin
  create type public.lf_report_reason as enum (
    'spam',
    'fake',
    'harassment',
    'inappropriate_photo',
    'underage',
    'other'
  );
exception
  when duplicate_object then null;
end $$;

create table if not exists public.lf_reports (
  id bigint generated always as identity primary key,
  reporter uuid not null references public.lf_profiles on delete cascade,
  target uuid not null references public.lf_profiles on delete cascade,
  reason public.lf_report_reason not null,
  note text not null default '' check (length(note) <= 1000),
  created_at timestamptz not null default now(),
  status text not null default 'open' check (status in ('open', 'reviewing', 'resolved', 'dismissed')),
  check (reporter <> target)
);

create index if not exists lf_reports_target_idx
  on public.lf_reports (target, created_at desc);

alter table public.lf_reports enable row level security;
revoke all on public.lf_reports from anon, authenticated;
grant insert (reporter, target, reason, note) on public.lf_reports to authenticated;

drop policy if exists reports_insert on public.lf_reports;
create policy reports_insert
  on public.lf_reports
  for insert
  to authenticated
  with check (reporter = auth.uid() and reporter <> target);

-- 3. Safety RPCs: block, unblock, list blocked, report (auto-block), unmatch
create or replace function public.lf_block(other_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
begin
  if u is null or other_id is null or u = other_id then
    raise exception 'Invalid block target';
  end if;

  insert into public.lf_blocks (blocker, blocked)
  values (u, other_id)
  on conflict (blocker, blocked) do nothing;

  delete from public.lf_matches
  where a = least(u, other_id)
    and b = greatest(u, other_id);
end;
$$;

create or replace function public.lf_unblock(other_id uuid)
returns void
language sql
volatile
security invoker
set search_path = ''
as $$
  delete from public.lf_blocks
  where blocker = auth.uid()
    and blocked = other_id;
$$;

create or replace function public.lf_blocked_users()
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    jsonb_agg(to_jsonb(p) order by b.created_at desc),
    '[]'::jsonb
  )
  from public.lf_blocks b
  join public.lf_profiles p on p.id = b.blocked
  where b.blocker = auth.uid();
$$;

create or replace function public.lf_report(
  other_id uuid,
  p_reason public.lf_report_reason,
  p_note text default ''
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
  v_note text := left(trim(coalesce(p_note, '')), 1000);
begin
  if u is null or other_id is null or u = other_id or p_reason is null then
    raise exception 'Invalid report';
  end if;

  insert into public.lf_reports (reporter, target, reason, note)
  values (u, other_id, p_reason, v_note);

  -- Auto-block reported user and remove active match.
  insert into public.lf_blocks (blocker, blocked)
  values (u, other_id)
  on conflict (blocker, blocked) do nothing;

  delete from public.lf_matches
  where a = least(u, other_id)
    and b = greatest(u, other_id);
end;
$$;

-- Unmatch removes the match row so neither user can send further messages
-- and the thread disappears from lf_inbox; historical messages are retained
-- in lf_messages for safety/moderation auditability.
create or replace function public.lf_unmatch(other_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
begin
  if u is null or other_id is null or u = other_id then
    raise exception 'Invalid unmatch target';
  end if;

  delete from public.lf_matches
  where a = least(u, other_id)
    and b = greatest(u, other_id);
end;
$$;

-- 4. DB-level Rate Limiting
-- 4a. Likes rate limit (100 likes per rolling 24 hours) inside lf_choose
alter table public.lf_decisions
  add column if not exists created_at timestamptz not null default now();

create index if not exists lf_decisions_actor_choice_created_idx
  on public.lf_decisions (actor, choice, created_at desc);

create or replace function public.lf_choose(other_id uuid, positive boolean)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  u uuid := auth.uid();
  v_recent_likes integer;
begin
  if u is null or other_id is null or u = other_id or positive is null then
    raise exception 'Invalid decision';
  end if;

  if public.lf_is_blocked(u, other_id) then
    raise exception 'BLOCKED_USER' using errcode = 'P0001';
  end if;

  if positive then
    select count(*)::integer into v_recent_likes
    from public.lf_decisions
    where actor = u
      and choice = 'like'
      and created_at >= now() - interval '24 hours';

    if v_recent_likes >= 100 then
      raise exception 'RATE_LIMIT_LIKES' using errcode = 'P0001';
    end if;
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended(least(u, other_id)::text || greatest(u, other_id)::text, 0)
  );

  insert into public.lf_decisions (actor, target, choice, created_at)
  values (u, other_id, case when positive then 'like' else 'pass' end, now())
  on conflict (actor, target) do nothing;

  if exists (
    select 1 from public.lf_decisions
    where actor = u and target = other_id and choice = 'like'
  ) and exists (
    select 1 from public.lf_decisions
    where actor = other_id and target = u and choice = 'like'
  ) then
    insert into public.lf_matches (a, b)
    values (least(u, other_id), greatest(u, other_id))
    on conflict do nothing;
    return true;
  end if;

  return false;
end;
$$;

-- 4b. Messages rate limit (30 messages per rolling 1 minute) via BEFORE INSERT trigger
create index if not exists lf_messages_sender_created_idx
  on public.lf_messages (sender, created_at desc);

create or replace function public.lf_enforce_message_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_recent_messages integer;
begin
  select count(*)::integer into v_recent_messages
  from public.lf_messages
  where sender = new.sender
    and created_at >= now() - interval '1 minute';

  if v_recent_messages >= 30 then
    raise exception 'RATE_LIMIT_MESSAGES' using errcode = 'P0001';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_lf_messages_rate_limit on public.lf_messages;
create trigger trg_lf_messages_rate_limit
  before insert on public.lf_messages
  for each row
  execute function public.lf_enforce_message_rate_limit();

-- 5. Function permissions
revoke all on function
  public.lf_is_blocked(uuid, uuid),
  public.lf_block(uuid),
  public.lf_unblock(uuid),
  public.lf_blocked_users(),
  public.lf_report(uuid, public.lf_report_reason, text),
  public.lf_unmatch(uuid),
  public.lf_choose(uuid, boolean),
  public.lf_enforce_message_rate_limit()
from public, anon;

grant execute on function
  public.lf_is_blocked(uuid, uuid),
  public.lf_block(uuid),
  public.lf_unblock(uuid),
  public.lf_blocked_users(),
  public.lf_report(uuid, public.lf_report_reason, text),
  public.lf_unmatch(uuid),
  public.lf_choose(uuid, boolean)
to authenticated;

commit;
