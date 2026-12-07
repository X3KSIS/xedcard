-- Cards: the digital business cards a user creates and shares.
-- A user may own at most three cards; the limit is enforced here, in the
-- database, so no client can bypass it.

create table public.cards (
  id                     uuid primary key default gen_random_uuid(),
  owner_id               uuid not null references public.profiles (id) on delete cascade,
  -- Used in the public URL /c/{slug}: 3-40 lowercase letters, digits and
  -- hyphens, not starting or ending with a hyphen.
  slug                   text not null unique
                           check (slug ~ '^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$'),
  title                  text not null
                           check (char_length(btrim(title)) between 1 and 60),
  is_published           boolean not null default false,
  allow_contact_exchange boolean not null default false,
  theme_color            text not null default '#0F766E'
                           check (theme_color ~ '^#[0-9A-Fa-f]{6}$'),
  background_color       text not null default '#FFFFFF'
                           check (background_color ~ '^#[0-9A-Fa-f]{6}$'),
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now()
);

comment on table public.cards is
  'Digital business cards. Maximum three per owner (enforced by trigger).';

create index cards_owner_id_idx on public.cards (owner_id);

create trigger cards_set_updated_at
  before update on public.cards
  for each row execute function public.set_updated_at();

-- Three-card limit ----------------------------------------------------------

-- Runs as the function owner so the count sees every card the owner has,
-- whoever is inserting. Locking the owner's profile row serialises
-- concurrent inserts for the same user, so two simultaneous requests cannot
-- both pass the check and create a fourth card.
create or replace function public.enforce_card_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  max_cards constant int := 3;
begin
  perform 1 from public.profiles where id = new.owner_id for update;

  if (select count(*) from public.cards where owner_id = new.owner_id) >= max_cards then
    raise exception 'card_limit_reached'
      using errcode = 'check_violation',
            detail  = format('A user can have at most %s cards.', max_cards);
  end if;

  return new;
end;
$$;

revoke execute on function public.enforce_card_limit() from public, anon, authenticated;

-- Fires on insert and when a card is moved to another owner.
create trigger cards_enforce_limit
  before insert or update of owner_id on public.cards
  for each row execute function public.enforce_card_limit();

-- Row Level Security --------------------------------------------------------

alter table public.cards enable row level security;

-- Visitors read published cards only through security definer functions.
revoke all on table public.cards from anon;

create policy "Owners can view their cards"
  on public.cards for select
  to authenticated
  using (owner_id = (select auth.uid()));

create policy "Owners can create cards for themselves"
  on public.cards for insert
  to authenticated
  with check (owner_id = (select auth.uid()));

create policy "Owners can update their cards"
  on public.cards for update
  to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

create policy "Owners can delete their cards"
  on public.cards for delete
  to authenticated
  using (owner_id = (select auth.uid()));
