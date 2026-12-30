-- RLS Security Verification Script for Love & Friend
-- Run against a Supabase/Postgres instance after applying migrations 001..004.
-- Wrapped in BEGIN ... ROLLBACK so no test data persists.
begin;

do $$
declare
  u_a uuid := '11111111-1111-1111-1111-111111111111';
  u_b uuid := '22222222-2222-2222-2222-222222222222';
  u_c uuid := '33333333-3333-3333-3333-333333333333';
  v_count integer;
  v_failed boolean;
  v_discover jsonb;
begin
  -- Seed 3 auth users (runs as postgres / service role before switching to authenticated)
  insert into auth.users (id, aud, role, email)
  values
    (u_a, 'authenticated', 'authenticated', 'rls_a@example.com'),
    (u_b, 'authenticated', 'authenticated', 'rls_b@example.com'),
    (u_c, 'authenticated', 'authenticated', 'rls_c@example.com')
  on conflict (id) do nothing;

  insert into public.lf_profiles (id, name, age, city, mode)
  values
    (u_a, 'User A', 25, 'TP. Hồ Chí Minh', 'both'),
    (u_b, 'User B', 26, 'TP. Hồ Chí Minh', 'both'),
    (u_c, 'User C', 27, 'TP. Hồ Chí Minh', 'both')
  on conflict (id) do nothing;

  -- Match B and C, and insert a private message between B and C
  insert into public.lf_matches (a, b) values (u_b, u_c) on conflict do nothing;
  insert into public.lf_messages (sender, recipient, body) values (u_b, u_c, 'Secret B to C');

  -- Seed a portrait object belonging to B
  insert into storage.objects (bucket_id, name, owner)
  values ('lf-portraits', u_b::text || '/avatar-test.jpg', u_b)
  on conflict do nothing;

  -- Seed a report filed by B against C
  insert into public.lf_reports (reporter, target, reason, note)
  values (u_b, u_c, 'spam', 'Confidential report');

  -- Switch to authenticated role as User A
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claim.sub', u_a::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', u_a::text, 'role', 'authenticated')::text, true);

  -- TEST 1: User A can only read their own row from lf_profiles (cannot scrape B & C)
  select count(*) into v_count from public.lf_profiles;
  if v_count <> 1 then
    raise exception 'FAIL TEST 1: Expected User A to see 1 profile via direct SELECT, got %', v_count;
  end if;

  -- TEST 2: User A cannot directly update last_active_at
  v_failed := false;
  begin
    update public.lf_profiles set last_active_at = now() - interval '10 days' where id = u_a;
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 2: User A was allowed to directly update last_active_at';
  end if;

  -- TEST 3: User A cannot read messages between B and C
  select count(*) into v_count from public.lf_messages;
  if v_count <> 0 then
    raise exception 'FAIL TEST 3: User A read % messages belonging to B-C', v_count;
  end if;

  -- TEST 4: User A cannot send a message to C without a match
  v_failed := false;
  begin
    insert into public.lf_messages (sender, recipient, body) values (u_a, u_c, 'Unsolicited');
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 4: User A sent a message to unmatched User C';
  end if;

  -- TEST 5: User A cannot delete B's portrait in storage.objects
  delete from storage.objects where bucket_id = 'lf-portraits' and name = u_b::text || '/avatar-test.jpg';
  get diagnostics v_count = row_count;
  if v_count <> 0 then
    raise exception 'FAIL TEST 5: User A deleted User B portrait (% rows)', v_count;
  end if;

  -- TEST 6: User A cannot read lf_reports
  v_failed := false;
  begin
    perform count(*) from public.lf_reports;
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 6: User A was allowed to SELECT from lf_reports';
  end if;

  -- TEST 7: Blocking hides user from lf_discover and denies portrait read
  perform public.lf_block(u_b);
  v_discover := public.lf_discover('date', 18, 100, null, 20, null, null);
  if (v_discover->'items')::text like '%' || u_b::text || '%' then
    raise exception 'FAIL TEST 7: Blocked User B still appeared in lf_discover';
  end if;
  if public.lf_can_read_portrait(u_b::text || '/avatar-test.jpg') then
    raise exception 'FAIL TEST 7b: Blocked User B portrait is still readable';
  end if;

  -- TEST 8: User A cannot probe arbitrary unmatched/unbookmarked user C via lf_get_profiles_by_ids
  if jsonb_array_length(public.lf_get_profiles_by_ids(array[u_c])) <> 0 then
    raise exception 'FAIL TEST 8: User A probed unrelated User C via lf_get_profiles_by_ids';
  end if;

  -- TEST 9: User A cannot spoof their photo to point to User B's storage path
  v_failed := false;
  begin
    update public.lf_profiles set photo = u_b::text || '/avatar-test.jpg' where id = u_a;
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 9: User A spoofed photo path belonging to User B';
  end if;

  -- TEST 10: User A cannot bookmark blocked User B
  v_failed := false;
  begin
    insert into public.lf_bookmarks (owner, target) values (u_a, u_b);
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 10: User A bookmarked blocked User B';
  end if;

  -- TEST 11: User A cannot tamper with approx_location via direct UPDATE
  v_failed := false;
  begin
    update public.lf_profiles set approx_location = null where id = u_a;
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL TEST 11: User A directly updated approx_location';
  end if;

  raise notice 'ALL RLS SECURITY TESTS PASSED!';
end $$;

rollback;
