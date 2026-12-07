-- Local development data, loaded by `supabase db reset`.
-- Never run against production. Lookup data (e.g. link_types) is seeded in
-- migrations so that every environment has it; this file holds sample data
-- only.
--
-- Demo login: demo@xedcard.test / password123

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  -- GoTrue expects these token columns to be empty strings, not null.
  confirmation_token, recovery_token, email_change, email_change_token_new
) values (
  '00000000-0000-0000-0000-000000000000',
  'd0d0d0d0-0000-4000-8000-000000000001',
  'authenticated', 'authenticated', 'demo@xedcard.test',
  extensions.crypt('password123', extensions.gen_salt('bf')), now(),
  '{"provider": "email", "providers": ["email"]}',
  '{"full_name": "Chanda Mwila"}',
  now(), now(), '', '', '', ''
);

insert into auth.identities (
  provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) values (
  'd0d0d0d0-0000-4000-8000-000000000001',
  'd0d0d0d0-0000-4000-8000-000000000001',
  '{"sub": "d0d0d0d0-0000-4000-8000-000000000001", "email": "demo@xedcard.test"}',
  'email', now(), now(), now()
);

-- The profile row itself is created by the on_auth_user_created trigger.
update public.profiles set
  professional_title = 'Software Engineering Graduate',
  bio                = 'Flutter and backend developer based in Lusaka. Open to junior developer roles.',
  phone              = '+260971234567',
  whatsapp_number    = '+260971234567',
  contact_email      = 'chanda@xedcard.test',
  location           = 'Lusaka, Zambia'
where id = 'd0d0d0d0-0000-4000-8000-000000000001';

insert into public.cards (id, owner_id, slug, title, is_published, allow_contact_exchange, theme_color) values
  ('d0d0d0d0-0000-4000-8000-0000000000c1', 'd0d0d0d0-0000-4000-8000-000000000001',
   'chanda-mwila', 'Professional', true, true, '#0F766E'),
  ('d0d0d0d0-0000-4000-8000-0000000000c2', 'd0d0d0d0-0000-4000-8000-000000000001',
   'chanda-dev', 'Developer portfolio', false, false, '#1D4ED8');

insert into public.card_links (card_id, link_type_id, url, sort_order) values
  ('d0d0d0d0-0000-4000-8000-0000000000c1',
   (select id from public.link_types where code = 'linkedin'),
   'https://www.linkedin.com/in/chanda-mwila-demo', 0),
  ('d0d0d0d0-0000-4000-8000-0000000000c1',
   (select id from public.link_types where code = 'website'),
   'https://example.com', 1),
  ('d0d0d0d0-0000-4000-8000-0000000000c2',
   (select id from public.link_types where code = 'github'),
   'https://github.com/chanda-mwila-demo', 0);
