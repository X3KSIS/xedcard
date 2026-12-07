-- pgTAP tests for public.profiles: sign-up trigger, RLS and updated_at.
begin;

create extension if not exists pgtap with schema extensions;

select plan(12);

-- Fixtures --------------------------------------------------------------------

insert into auth.users (id, email, raw_user_meta_data) values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com', '{"full_name": "  Alice Banda  "}'),
  ('22222222-2222-2222-2222-222222222222', 'bwalya@example.com', '{}');

-- Structure -------------------------------------------------------------------

select has_table('public', 'profiles', 'profiles table exists');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.profiles'::regclass),
  'RLS is enabled on profiles'
);

-- Sign-up trigger -------------------------------------------------------------

select is(
  (select full_name from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'Alice Banda',
  'sign-up creates a profile with the trimmed full name from metadata'
);

select is(
  (select full_name from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
  null,
  'sign-up without a name still creates a profile'
);

-- RLS: reading ----------------------------------------------------------------

-- Act as Alice, the way PostgREST does for a request with her JWT.
set local role authenticated;
set local request.jwt.claims to '{"sub": "11111111-1111-1111-1111-111111111111"}';

select results_eq(
  'select id from public.profiles',
  $$values ('11111111-1111-1111-1111-111111111111'::uuid)$$,
  'a user sees only their own profile'
);

-- RLS: writing ----------------------------------------------------------------

update public.profiles set bio = 'Software developer in Lusaka'
  where id = '11111111-1111-1111-1111-111111111111';

-- Attempt to change someone else's profile: RLS filters the row out.
update public.profiles set bio = 'hacked'
  where id = '22222222-2222-2222-2222-222222222222';

select throws_ok(
  $$insert into public.profiles (id) values (gen_random_uuid())$$,
  '42501',
  'permission denied for table profiles',
  'users cannot insert profiles directly'
);

select throws_ok(
  $$delete from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501',
  'permission denied for table profiles',
  'users cannot delete profiles directly'
);

select throws_ok(
  $$update public.profiles set phone = '0971234567'
    where id = '11111111-1111-1111-1111-111111111111'$$,
  '23514',
  null,
  'phone numbers must be in international format'
);

reset role;

select is(
  (select bio from public.profiles where id = '11111111-1111-1111-1111-111111111111'),
  'Software developer in Lusaka',
  'a user can update their own profile'
);

select is(
  (select bio from public.profiles where id = '22222222-2222-2222-2222-222222222222'),
  null,
  'a user cannot update another user''s profile'
);

-- Anonymous visitors ----------------------------------------------------------

set local role anon;

select throws_ok(
  'select * from public.profiles',
  '42501',
  'permission denied for table profiles',
  'anonymous visitors cannot read profiles directly'
);

reset role;

-- updated_at trigger ----------------------------------------------------------

-- The trigger overrides any value supplied, so force an old value with the
-- trigger disabled, then make a real edit.
alter table public.profiles disable trigger profiles_set_updated_at;
update public.profiles set updated_at = '2020-01-01'
  where id = '22222222-2222-2222-2222-222222222222';
alter table public.profiles enable trigger profiles_set_updated_at;
update public.profiles set location = 'Kitwe'
  where id = '22222222-2222-2222-2222-222222222222';

select ok(
  (select updated_at > '2020-01-01' from public.profiles
    where id = '22222222-2222-2222-2222-222222222222'),
  'updated_at is refreshed on every update'
);

select * from finish();

rollback;
