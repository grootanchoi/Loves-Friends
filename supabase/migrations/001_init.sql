-- Run once in a new Supabase project.
begin;
create table public.lf_profiles (
  id uuid primary key references auth.users on delete cascade,
  name text not null check(length(trim(name)) between 1 and 40),
  age integer not null check(age between 18 and 100),
  photo text not null default '',
  bio text not null default '' check(length(bio)<=500),
  interests text[] not null default '{}' check(cardinality(interests)<=8),
  city text not null check(length(trim(city)) between 1 and 80),
  job text not null default '' check(length(job)<=80),
  prompt text not null default '' check(length(prompt)<=250),
  mode text not null check(mode in ('friend','date','both'))
);
create table public.lf_decisions (
  actor uuid references public.lf_profiles on delete cascade,
  target uuid references public.lf_profiles on delete cascade,
  choice text not null check(choice in ('pass','like')),
  primary key(actor,target), check(actor<>target)
);
create table public.lf_matches (
  a uuid references public.lf_profiles on delete cascade,
  b uuid references public.lf_profiles on delete cascade,
  primary key(a,b), check(a<b)
);
create table public.lf_messages (
  id bigint generated always as identity primary key,
  sender uuid not null references public.lf_profiles on delete cascade,
  recipient uuid not null references public.lf_profiles on delete cascade,
  body text not null check(length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index lf_messages_pair on public.lf_messages(sender,recipient,created_at);
alter table public.lf_profiles enable row level security;
alter table public.lf_decisions enable row level security;
alter table public.lf_matches enable row level security;
alter table public.lf_messages enable row level security;
revoke all on public.lf_profiles,public.lf_decisions,public.lf_matches,public.lf_messages from anon,authenticated;
grant select,insert,update on public.lf_profiles to authenticated;
grant select,delete on public.lf_decisions to authenticated;
grant select on public.lf_matches,public.lf_messages to authenticated;
grant insert(sender,recipient,body) on public.lf_messages to authenticated;
create policy profiles_read on public.lf_profiles for select to authenticated using(true);
create policy profiles_add on public.lf_profiles for insert to authenticated with check(id=auth.uid());
create policy profiles_edit on public.lf_profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy decisions_read on public.lf_decisions for select to authenticated using(actor=auth.uid());
create policy decisions_reset on public.lf_decisions for delete to authenticated using(actor=auth.uid() and choice='pass');
create policy matches_read on public.lf_matches for select to authenticated using(auth.uid() in (a,b));
create policy messages_read on public.lf_messages for select to authenticated using(auth.uid() in (sender,recipient));
create policy messages_send on public.lf_messages for insert to authenticated with check(sender=auth.uid() and exists (
  select 1 from public.lf_matches where a=least(sender,recipient) and b=greatest(sender,recipient)
));
create function public.lf_choose(other_id uuid,positive boolean) returns boolean
language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();
begin
  if u is null or u=other_id or positive is null then raise exception 'Invalid decision'; end if;
  perform pg_advisory_xact_lock(hashtextextended(least(u,other_id)::text||greatest(u,other_id)::text,0));
  insert into public.lf_decisions values(u,other_id,case when positive then 'like' else 'pass' end)
  on conflict(actor,target) do nothing;
  if exists(select 1 from public.lf_decisions where actor=u and target=other_id and choice='like')
    and exists(select 1 from public.lf_decisions where actor=other_id and target=u and choice='like') then
    insert into public.lf_matches values(least(u,other_id),greatest(u,other_id)) on conflict do nothing;
    return true;
  end if;
  return false;
end; $$;
create function public.lf_snapshot() returns jsonb language sql stable security invoker set search_path='' as $$
select jsonb_build_object(
  'me',(select to_jsonb(p) from public.lf_profiles p where p.id=auth.uid()),
  'profiles',coalesce((select jsonb_agg(to_jsonb(p) order by p.name,p.id) from public.lf_profiles p where p.id<>auth.uid()),'[]'::jsonb),
  'decisions',coalesce((select jsonb_object_agg(target,choice) from public.lf_decisions where actor=auth.uid()),'{}'::jsonb),
  'matched',coalesce((select jsonb_agg(case when a=auth.uid() then b else a end) from public.lf_matches where auth.uid() in (a,b)),'[]'::jsonb)
); $$;
revoke all on function public.lf_choose(uuid,boolean),public.lf_snapshot() from public,anon;
grant execute on function public.lf_choose(uuid,boolean),public.lf_snapshot() to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('lf-portraits','lf-portraits',true,3145728,array['image/jpeg','image/png','image/webp']);
create policy portrait_upload on storage.objects for insert to authenticated with check(
  bucket_id='lf-portraits' and (storage.foldername(name))[1]=auth.uid()::text
);
commit;
