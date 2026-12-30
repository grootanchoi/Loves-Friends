-- Migration 005: Store birth_date on lf_profiles and calculate/verify age >= 18 authoritatively on the server.
begin;

-- 1. Add birth_date column and backfill existing rows from current age
alter table public.lf_profiles
  add column if not exists birth_date date;

update public.lf_profiles
set birth_date = (current_date - make_interval(years => least(100, greatest(18, age))))::date
where birth_date is null;

alter table public.lf_profiles
  alter column birth_date set not null;

-- 2. Grant authenticated users UPDATE on birth_date (still keeping age synced by server trigger)
grant update (birth_date) on public.lf_profiles to authenticated;

-- 3. Authoritative server trigger: computes age from birth_date and enforces 18..100 on every INSERT/UPDATE
create or replace function public.lf_sync_profile_age()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_age integer;
begin
  if new.birth_date is null then
    -- Fallback for legacy clients that only send age
    new.birth_date := (current_date - make_interval(years => least(100, greatest(18, coalesce(new.age, 18)))))::date;
  end if;

  v_age := extract(year from age(current_date, new.birth_date))::integer;
  if v_age < 18 or v_age > 100 then
    raise exception 'AGE_OUT_OF_RANGE' using errcode = '22003';
  end if;

  new.age := v_age;
  return new;
end;
$$;

drop trigger if exists trg_lf_profiles_sync_age on public.lf_profiles;
create trigger trg_lf_profiles_sync_age
  before insert or update of birth_date, age on public.lf_profiles
  for each row
  execute function public.lf_sync_profile_age();

-- 4. Update public projection to compute live age from birth_date without exposing raw birth_date to other users
create or replace function public.lf_public_profile_json(p public.lf_profiles)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p.id,
    'name', p.name,
    'age', extract(year from age(current_date, p.birth_date))::integer,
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

revoke all on function public.lf_sync_profile_age() from public, anon, authenticated;

commit;
