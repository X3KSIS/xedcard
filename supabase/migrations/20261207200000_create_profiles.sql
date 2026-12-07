-- Profiles: one row per auth user, created automatically on sign-up.
--
-- profiles.id is both the primary key and a foreign key to auth.users(id),
-- which makes the 1:1 relationship explicit and lets account deletion
-- cascade to all of the user's data.

-- Shared trigger function that keeps updated_at current on every table
-- that has one.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create table public.profiles (
  id                 uuid primary key references auth.users (id) on delete cascade,
  full_name          text check (char_length(full_name) <= 100),
  professional_title text check (char_length(professional_title) <= 100),
  bio                text check (char_length(bio) <= 500),
  -- Path inside the "avatars" storage bucket, not a full URL.
  avatar_path        text check (char_length(avatar_path) <= 500),
  -- Phone numbers are stored in international format, e.g. +260971234567.
  phone              text check (phone ~ '^\+[1-9][0-9]{6,14}$'),
  whatsapp_number    text check (whatsapp_number ~ '^\+[1-9][0-9]{6,14}$'),
  -- The email shown on cards; may differ from the login email.
  contact_email      text check (
    char_length(contact_email) <= 254
    and contact_email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'
  ),
  location           text check (char_length(location) <= 100),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);

comment on table public.profiles is
  'Public-facing profile details for each user (1:1 with auth.users).';

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Create a profile whenever a user signs up. Runs as the function owner
-- because the signing-up user has no session yet. The full name comes from
-- the sign-up metadata and is trimmed to fit the column so a long name can
-- never block registration.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    nullif(left(btrim(new.raw_user_meta_data ->> 'full_name'), 100), '')
  );
  return new;
end;
$$;

-- Only the auth trigger may call this function.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Row Level Security --------------------------------------------------------

alter table public.profiles enable row level security;

-- Visitors never read tables directly; public data is served by
-- security definer functions instead.
revoke all on table public.profiles from anon;

-- Rows are inserted only by handle_new_user and deleted only by the cascade
-- from auth.users, so signed-in users get select and update on their own
-- row and nothing else.
revoke insert, delete, truncate on table public.profiles from authenticated;

create policy "Users can view their own profile"
  on public.profiles for select
  to authenticated
  using (id = (select auth.uid()));

create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));
