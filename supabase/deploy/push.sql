begin;
do $$ begin if 'YOUR_PROJECT_REF' like 'YOUR_%' or 'YOUR_PUBLISHABLE_KEY' like 'YOUR_%' then raise exception 'Replace project ref and publishable key first'; end if; end $$;
create extension if not exists pg_net;
do $$
begin
  if not exists (select 1 from vault.secrets where name='lf_push_hook') then
    perform vault.create_secret(gen_random_uuid()::text || gen_random_uuid()::text, 'lf_push_hook');
  end if;
end $$;

create or replace function public.lf_check_hook(candidate text)
returns boolean language sql security definer set search_path='' as $$
  select exists(select 1 from vault.decrypted_secrets
    where name='lf_push_hook' and decrypted_secret=candidate);
$$;
revoke all on function public.lf_check_hook(text) from public, anon, authenticated;
grant execute on function public.lf_check_hook(text) to service_role;

create or replace function public.lf_notify_insert()
returns trigger language plpgsql security definer set search_path='' as $$
declare
  k text;
  r jsonb := to_jsonb(new);
begin
  if not exists(select 1 from public.lf_devices
    where user_id in ((r->>'recipient')::uuid,(r->>'a')::uuid,(r->>'b')::uuid)) then
    return new;
  end if;
  select decrypted_secret into strict k from vault.decrypted_secrets where name='lf_push_hook';
  perform net.http_post(
    url := 'https://YOUR_PROJECT_REF.supabase.co/functions/v1/send-push',
    headers := jsonb_build_object('Content-Type','application/json','apikey','YOUR_PUBLISHABLE_KEY','x-webhook-secret',k),
    body := jsonb_build_object('type','INSERT','table',tg_table_name,'record',r),
    timeout_milliseconds := 15000
  );
  return new;
exception when others then
  raise warning 'Push scheduling failed (%)', sqlstate;
  return new;
end $$;
revoke all on function public.lf_notify_insert() from public, anon, authenticated;
create or replace trigger lf_message_push after insert on public.lf_messages
for each row execute function public.lf_notify_insert();
create or replace trigger lf_match_push after insert on public.lf_matches
for each row execute function public.lf_notify_insert();
commit;
select count(*) as hooks from pg_trigger where tgname in ('lf_message_push','lf_match_push');

