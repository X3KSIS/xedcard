-- Links shown on a card (LinkedIn, GitHub, website...), categorised by a
-- lookup table rather than an enum so new link types are a data change.

create table public.link_types (
  id         uuid primary key default gen_random_uuid(),
  -- Stable identifier used by the apps, e.g. to pick an icon.
  code       text not null unique check (code ~ '^[a-z][a-z0-9_]{0,29}$'),
  label      text not null check (char_length(label) between 1 and 50),
  sort_order int  not null default 0 check (sort_order >= 0),
  created_at timestamptz not null default now()
);

comment on table public.link_types is
  'Lookup table of supported card link kinds.';

insert into public.link_types (code, label, sort_order) values
  ('website',   'Website',     10),
  ('linkedin',  'LinkedIn',    20),
  ('github',    'GitHub',      30),
  ('portfolio', 'Portfolio',   40),
  ('x',         'X (Twitter)', 50),
  ('facebook',  'Facebook',    60),
  ('instagram', 'Instagram',   70),
  ('tiktok',    'TikTok',      80),
  ('youtube',   'YouTube',     90),
  ('other',     'Other',      100);

create table public.card_links (
  id           uuid primary key default gen_random_uuid(),
  card_id      uuid not null references public.cards (id) on delete cascade,
  link_type_id uuid not null references public.link_types (id) on delete restrict,
  -- Optional display text; the app falls back to the link type's label.
  label        text check (char_length(label) between 1 and 50),
  -- Only web links are allowed, which rules out javascript: and data: URLs.
  url          text not null
                 check (url ~* '^https?://[^\s]+$' and char_length(url) <= 2048),
  sort_order   int not null default 0 check (sort_order >= 0),
  is_visible   boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.card_links is
  'Links displayed on a card, in sort_order, when is_visible is true.';

create index card_links_card_id_idx on public.card_links (card_id);
create index card_links_link_type_id_idx on public.card_links (link_type_id);

create trigger card_links_set_updated_at
  before update on public.card_links
  for each row execute function public.set_updated_at();

-- Row Level Security --------------------------------------------------------

alter table public.link_types enable row level security;
alter table public.card_links enable row level security;

-- Lookup data is managed by migrations only: signed-in users may read it.
revoke all on table public.link_types from anon, authenticated;
grant select on table public.link_types to authenticated;

create policy "Signed-in users can view link types"
  on public.link_types for select
  to authenticated
  using (true);

revoke all on table public.card_links from anon;

-- A link belongs to whoever owns its card. The same check is used for
-- with check, so a link can never be attached or moved to someone else's
-- card.
create policy "Owners can view their card links"
  on public.card_links for select
  to authenticated
  using (exists (
    select 1 from public.cards c
    where c.id = card_id and c.owner_id = (select auth.uid())
  ));

create policy "Owners can add links to their cards"
  on public.card_links for insert
  to authenticated
  with check (exists (
    select 1 from public.cards c
    where c.id = card_id and c.owner_id = (select auth.uid())
  ));

create policy "Owners can update their card links"
  on public.card_links for update
  to authenticated
  using (exists (
    select 1 from public.cards c
    where c.id = card_id and c.owner_id = (select auth.uid())
  ))
  with check (exists (
    select 1 from public.cards c
    where c.id = card_id and c.owner_id = (select auth.uid())
  ));

create policy "Owners can delete their card links"
  on public.card_links for delete
  to authenticated
  using (exists (
    select 1 from public.cards c
    where c.id = card_id and c.owner_id = (select auth.uid())
  ));
