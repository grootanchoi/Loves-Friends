-- Migration 008: Second-pass independent security audit hardening.
-- Fixes:
--   1. Restrict INSERT columns on lf_profiles so clients cannot forge last_active_at or approx_location on signup.
--   2. Tighten lf_can_read_portrait to require match, bookmark, or active mode-compatible discovery eligibility.
--   3. Rate-limit lf_report (max 10 reports / 24h per reporter) and deduplicate repeated reports on same target.
--   4. Cap lf_devices to at most 10 tokens per user (prevents FCM fan-out amplification DoS in send-push).
begin;

-- 1. Column-level INSERT grant on lf_profiles (matches column-level UPDATE grant)
revoke insert on public.lf_profiles from authenticated;
grant insert (id, name, age, birth_date, photo, bio, interests, city, job, prompt, mode)
  on public.lf_profiles
  to authenticated;

-- 2. Tighten portrait read authorization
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
  v_me_mode text;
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

  -- Allow if matched or bookmarked
  if exists (
    select 1 from public.lf_matches m
    where m.a = least(u, owner_id) and m.b = greatest(u, owner_id)
  ) or exists (
    select 1 from public.lf_bookmarks b
    where b.owner = u and b.target = owner_id
  ) then
    return true;
  end if;

  -- Otherwise allow only if target is mode-compatible and not already passed
  select coalesce(mode, 'both') into v_me_mode
  from public.lf_profiles
  where id = u;

  return exists (
    select 1 from public.lf_profiles p
    where p.id = owner_id
      and (v_me_mode = 'both' or p.mode = 'both' or p.mode = v_me_mode)
      and not exists (
        select 1 from public.lf_decisions d
        where d.actor = u and d.target = owner_id and d.choice = 'pass'
      )
  );
end;
$$;

-- 3. Rate-limit lf_report to prevent moderation queue flooding (max 10 / 24h)
create index if not exists lf_reports_reporter_created_idx
  on public.lf_reports (reporter, created_at desc);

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
  v_recent_reports integer;
begin
  if u is null or other_id is null or u = other_id or p_reason is null then
    raise exception 'Invalid report';
  end if;

  select count(*)::integer into v_recent_reports
  from public.lf_reports
  where reporter = u
    and created_at >= now() - interval '24 hours';

  if v_recent_reports >= 10 then
    raise exception 'RATE_LIMIT_REPORTS' using errcode = 'P0001';
  end if;

  if not exists (
    select 1 from public.lf_reports
    where reporter = u
      and target = other_id
      and created_at >= now() - interval '24 hours'
  ) then
    insert into public.lf_reports (reporter, target, reason, note)
    values (u, other_id, p_reason, v_note);
  end if;

  insert into public.lf_blocks (blocker, blocked)
  values (u, other_id)
  on conflict (blocker, blocked) do nothing;

  delete from public.lf_matches
  where a = least(u, other_id)
    and b = greatest(u, other_id);
end;
$$;

-- 4. Cap lf_devices at 10 tokens per user (evicting oldest tokens on insert)
create or replace function public.lf_enforce_device_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.lf_devices
  where user_id = new.user_id
    and token in (
      select token
      from public.lf_devices
      where user_id = new.user_id
      order by updated_at desc
      offset 9
    );
  return new;
end;
$$;

drop trigger if exists trg_lf_devices_limit on public.lf_devices;
create trigger trg_lf_devices_limit
  before insert on public.lf_devices
  for each row
  execute function public.lf_enforce_device_limit();

revoke all on function
  public.lf_can_read_portrait(text),
  public.lf_report(uuid, public.lf_report_reason, text),
  public.lf_enforce_device_limit()
from public, anon;

grant execute on function
  public.lf_can_read_portrait(text),
  public.lf_report(uuid, public.lf_report_reason, text)
to authenticated;

commit;
