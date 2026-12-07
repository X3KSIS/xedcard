-- pgTAP tests for public.link_types and public.card_links.
begin;

create extension if not exists pgtap with schema extensions;

select plan(13);

-- Fixtures --------------------------------------------------------------------

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'bwalya@example.com');

insert into public.cards (id, owner_id, slug, title) values
  ('aaaaaaaa-0000-0000-0000-000000000001',
   '11111111-1111-1111-1111-111111111111', 'alice', 'Alice'),
  ('bbbbbbbb-0000-0000-0000-000000000001',
   '22222222-2222-2222-2222-222222222222', 'bwalya', 'Bwalya');

insert into public.card_links (id, card_id, link_type_id, url) values
  ('bbbbbbbb-1111-0000-0000-000000000001',
   'bbbbbbbb-0000-0000-0000-000000000001',
   (select id from public.link_types where code = 'github'),
   'https://github.com/bwalya');

-- Structure -------------------------------------------------------------------

select ok(
  (select relrowsecurity from pg_class where oid = 'public.link_types'::regclass),
  'RLS is enabled on link_types'
);

select ok(
  (select relrowsecurity from pg_class where oid = 'public.card_links'::regclass),
  'RLS is enabled on card_links'
);

-- Acting as Alice -------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims to '{"sub": "11111111-1111-1111-1111-111111111111"}';

select ok(
  (select count(*) >= 10 from public.link_types),
  'signed-in users can read the seeded link types'
);

select throws_ok(
  $$insert into public.link_types (code, label) values ('myspace', 'MySpace')$$,
  '42501',
  'permission denied for table link_types',
  'users cannot add link types'
);

select lives_ok(
  $$insert into public.card_links (card_id, link_type_id, url) values
      ('aaaaaaaa-0000-0000-0000-000000000001',
       (select id from public.link_types where code = 'linkedin'),
       'https://www.linkedin.com/in/alice')$$,
  'a user can add a link to their own card'
);

select results_eq(
  'select url from public.card_links',
  $$values ('https://www.linkedin.com/in/alice')$$,
  'a user sees only links on their own cards'
);

select throws_ok(
  $$insert into public.card_links (card_id, link_type_id, url) values
      ('bbbbbbbb-0000-0000-0000-000000000001',
       (select id from public.link_types where code = 'website'),
       'https://spam.example.com')$$,
  '42501',
  'new row violates row-level security policy for table "card_links"',
  'a user cannot add a link to someone else''s card'
);

select throws_ok(
  $$update public.card_links set card_id = 'bbbbbbbb-0000-0000-0000-000000000001'
    where url = 'https://www.linkedin.com/in/alice'$$,
  '42501',
  null,
  'a user cannot move a link to someone else''s card'
);

select throws_ok(
  $$insert into public.card_links (card_id, link_type_id, url) values
      ('aaaaaaaa-0000-0000-0000-000000000001',
       (select id from public.link_types where code = 'website'),
       'javascript:alert(1)')$$,
  '23514',
  null,
  'only http and https links are allowed'
);

-- Writes to Bwalya's link are silently filtered out by RLS.
update public.card_links set url = 'https://evil.example.com'
  where id = 'bbbbbbbb-1111-0000-0000-000000000001';
delete from public.card_links where id = 'bbbbbbbb-1111-0000-0000-000000000001';

reset role;

select is(
  (select url from public.card_links where id = 'bbbbbbbb-1111-0000-0000-000000000001'),
  'https://github.com/bwalya',
  'a user cannot update or delete links on someone else''s card'
);

-- Cascades --------------------------------------------------------------------

delete from public.cards where id = 'aaaaaaaa-0000-0000-0000-000000000001';

select is(
  (select count(*)::int from public.card_links
    where card_id = 'aaaaaaaa-0000-0000-0000-000000000001'),
  0,
  'deleting a card deletes its links'
);

-- Anonymous visitors ----------------------------------------------------------

set local role anon;

select throws_ok(
  'select * from public.card_links',
  '42501',
  'permission denied for table card_links',
  'anonymous visitors cannot read card links directly'
);

select throws_ok(
  'select * from public.link_types',
  '42501',
  'permission denied for table link_types',
  'anonymous visitors cannot read link types directly'
);

reset role;

select * from finish();

rollback;
