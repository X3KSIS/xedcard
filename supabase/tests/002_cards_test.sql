-- pgTAP tests for public.cards: RLS, constraints and the three-card limit.
begin;

create extension if not exists pgtap with schema extensions;

select plan(14);

-- Fixtures --------------------------------------------------------------------

insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com'),
  ('22222222-2222-2222-2222-222222222222', 'bwalya@example.com');

insert into public.cards (id, owner_id, slug, title) values
  ('bbbbbbbb-0000-0000-0000-000000000001',
   '22222222-2222-2222-2222-222222222222', 'bwalya', 'Bwalya''s card');

-- Structure -------------------------------------------------------------------

select has_table('public', 'cards', 'cards table exists');

select ok(
  (select relrowsecurity from pg_class where oid = 'public.cards'::regclass),
  'RLS is enabled on cards'
);

-- Acting as Alice -------------------------------------------------------------

set local role authenticated;
set local request.jwt.claims to '{"sub": "11111111-1111-1111-1111-111111111111"}';

select lives_ok(
  $$insert into public.cards (owner_id, slug, title) values
      ('11111111-1111-1111-1111-111111111111', 'alice-work', 'Work'),
      ('11111111-1111-1111-1111-111111111111', 'alice-personal', 'Personal'),
      ('11111111-1111-1111-1111-111111111111', 'alice-jobs', 'Job hunting')$$,
  'a user can create three cards'
);

select throws_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('11111111-1111-1111-1111-111111111111', 'alice-fourth', 'Fourth')$$,
  '23514',
  'card_limit_reached',
  'a fourth card is rejected'
);

delete from public.cards where slug = 'alice-jobs';

select lives_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('11111111-1111-1111-1111-111111111111', 'alice-new', 'New')$$,
  'deleting a card frees a slot'
);

select results_eq(
  'select slug from public.cards order by slug',
  $$values ('alice-new'), ('alice-personal'), ('alice-work')$$,
  'a user sees only their own cards'
);

select throws_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('22222222-2222-2222-2222-222222222222', 'not-mine', 'Not mine')$$,
  '42501',
  'new row violates row-level security policy for table "cards"',
  'a user cannot create a card for someone else'
);

select throws_ok(
  $$update public.cards set owner_id = '22222222-2222-2222-2222-222222222222'
    where slug = 'alice-work'$$,
  '42501',
  null,
  'a user cannot give a card away'
);

-- Writes to Bwalya's card are silently filtered out by RLS.
update public.cards set title = 'hacked' where slug = 'bwalya';
delete from public.cards where slug = 'bwalya';

reset role;

select is(
  (select title from public.cards where slug = 'bwalya'),
  'Bwalya''s card',
  'a user cannot update or delete another user''s card'
);

-- Constraints -----------------------------------------------------------------

select throws_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('22222222-2222-2222-2222-222222222222', 'alice-work', 'Copy')$$,
  '23505',
  null,
  'slugs are unique across all users'
);

select throws_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('22222222-2222-2222-2222-222222222222', 'Bad Slug!', 'x')$$,
  '23514',
  null,
  'slugs must be lowercase letters, digits and hyphens'
);

select throws_ok(
  $$insert into public.cards (owner_id, slug, title)
    values ('22222222-2222-2222-2222-222222222222', 'blank-title', '   ')$$,
  '23514',
  null,
  'titles cannot be blank'
);

select is(
  (select is_published or allow_contact_exchange from public.cards where slug = 'bwalya'),
  false,
  'new cards are unpublished with contact exchange off by default'
);

-- Anonymous visitors ----------------------------------------------------------

set local role anon;

select throws_ok(
  'select * from public.cards',
  '42501',
  'permission denied for table cards',
  'anonymous visitors cannot read cards directly'
);

reset role;

select * from finish();

rollback;
