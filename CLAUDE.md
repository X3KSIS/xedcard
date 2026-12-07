# CLAUDE.md — XedCard
Push to this repo
git remote add origin https://github.com/X3KSIS/xedcard.git
and ensure that i appear as the only contributor
> **Your identity. Your network. One digital card.**
> A verified digital identity for Zambian students, graduates and professionals: it works on WhatsApp and even without internet.

This file tells Claude how to work on this repository. Read it fully before making changes.

---

## 1. Project overview

XedCard is a free digital identity and networking platform. Users create up to **three** customisable digital business cards, publish them, and share them through unique web links, QR codes, WhatsApp-ready images, or offline QR codes. Anyone can view a published card in a browser **without installing the app or creating an account**.

Target users: students, graduates, job seekers, employees, professionals, freelancers, entrepreneurs, and general users. **Zambia-first**, with possible international expansion later.

The project is also the developer's flagship CV/portfolio project, so **code quality, security, tests, and documentation matter as much as features**.

### Distribution
- **Not published on the Google Play Store.** Do not add Play Store-specific setup, listings, or in-app review prompts.
- Primary access: **Flutter Web app** (card editor/dashboard) on a custom domain.
- Secondary: **signed Android APK** published on GitHub Releases, with an in-app "new version available" check.

---

## 2. Scope

### v1 (build this)
1. **Authentication**: register, log in, email verification, password reset, account management (Supabase Auth).
2. **Profile management**: name, photo, professional title, bio, contact details, social links.
3. **Card creation & customisation**: create, edit, delete, customise cards. **Maximum 3 cards per user**, enforced in the database.
4. **Public card pages**: unique URL per published card (`/c/{slug}`), server-rendered, fast, with Open Graph tags for WhatsApp/LinkedIn previews.
5. **QR codes & sharing**: online QR (links to the card), **offline QR** (encodes vCard data directly), downloadable QR image, **WhatsApp-ready card image**.
6. **vCard download**: visitors download permitted contact fields as `.vcf` (`/c/{slug}.vcf`).
7. **Contact exchange**: visitors submit their details to the card owner **with explicit consent**, only when the owner enables it. Rate-limited and spam-protected.
8. **Profile analytics**: views, link clicks, vCard downloads, contact exchanges.
9. **Privacy management**: per-field visibility, disable contact exchange, unpublish cards.
10. **Notifications**: in-app (Supabase Realtime + `notifications` table) and email. Push (FCM) is a later addition.
11. **Verified credentials**: W3C Verifiable Credentials, signed JWTs (Ed25519). **v1 starts with verified work email** (XedCard-issued credential). Issuer portal for organisations comes after.
12. **Job-seeker mode**: "Open to work" status, target roles, skills, education, portfolio, CV PDF (uploaded or generated from the card).

### v2 / later (do NOT build unless asked)
- Issuer portal for organisations (universities, employers)
- "Where we met" networking log and Event mode
- FCM push notifications
- Bemba / Nyanja localisation (but **structure all UI strings for i18n from day one**)
- Mobile money "Pay me" section
- Printable business card, organisation/team cards, per-recipient tracked links

### Explicitly out of scope
- **Blockchain / crypto / wallets.** Do not add these.
- Play Store publishing.
- Paid tiers or payments.

---

## 3. Technology stack

| Layer | Technology |
|---|---|
| Card editor app | **Flutter (Dart)**: Web + Android APK |
| State management | **Riverpod** |
| Routing | **go_router** (must support real web URLs) |
| Key Flutter packages | `supabase_flutter`, `qr_flutter`, `image_picker`, `image_cropper`, `share_plus`, `url_launcher`, `fl_chart` |
| Public card pages | **Astro (SSR), TypeScript**: minimal client JS |
| Public site hosting | **Cloudflare Pages** (or Vercel) |
| Database | **Supabase PostgreSQL** |
| Security | **Row Level Security** + `security definer` functions |
| Auth | **Supabase Auth** |
| Files | **Supabase Storage** |
| Server logic | **Postgres functions/triggers** + **Supabase Edge Functions (TypeScript/Deno)** |
| Realtime | **Supabase Realtime** (in-app notifications) |
| Email | **Resend** or **Brevo** as custom SMTP for Supabase Auth |
| Credentials | **`jose`** (signing/verification), **Supabase Vault** (private keys), **`did:web`** (issuer public keys) |
| Error tracking | **Sentry** |
| CI/CD | **GitHub Actions** |
| DB tooling | **Supabase CLI** (migrations, local dev, `supabase test db` with **pgTAP**) |

Do not introduce new frameworks, state-management libraries, or backend services without asking first.

---

## 4. Repository structure

```
xedcard/
├── CLAUDE.md
├── README.md
├── app/                      # Flutter app (web + Android)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/              # app shell, router, theme, config
│   │   ├── core/             # shared utils, errors, constants, widgets
│   │   ├── l10n/             # localisation (ARB files)
│   │   └── features/
│   │       ├── auth/
│   │       ├── profile/
│   │       ├── cards/
│   │       ├── sharing/      # QR, offline QR, WhatsApp image
│   │       ├── analytics/
│   │       ├── contacts/     # contact exchange inbox
│   │       ├── credentials/
│   │       ├── job_seeker/
│   │       └── notifications/
│   └── test/
├── web/                      # Astro public site
│   └── src/
│       ├── pages/
│       │   ├── c/[slug].astro
│       │   ├── c/[slug].vcf.ts
│       │   └── verify/[id].astro
│       ├── components/
│       └── lib/
└── supabase/
    ├── migrations/           # ALL schema changes live here
    ├── functions/            # Edge Functions
    ├── tests/                # pgTAP tests
    └── seed.sql              # lookup data + dev sample data
```

### Flutter feature layout
Each feature folder follows:
```
features/<feature>/
├── data/          # repositories, Supabase calls, DTOs
├── domain/        # models/entities
└── presentation/  # screens, widgets, Riverpod providers
```
UI code must **never** call Supabase directly; always go through a repository.

---

## 5. Database conventions

- **Every schema change is a migration** in `supabase/migrations/`, created with `supabase migration new <name>`. Never describe dashboard-only changes.
- **Use lookup tables, not Postgres enums**, for categorical values (e.g. `link_types`, `credential_types`, `event_types`, `notification_types`). Seed them in migrations or `seed.sql`.
- Table and column names: `snake_case`, plural table names.
- Every table has `id` (uuid, `gen_random_uuid()`), `created_at timestamptz default now()`, and `updated_at` where rows are edited (maintained by a trigger).
- Use foreign keys, `not null`, `unique` and `check` constraints wherever they express a real rule.
- **Business rules are enforced in the database**, not just the app (e.g. the 3-card limit via trigger).

### Core tables (v1)
- `profiles`: 1:1 with `auth.users`
- `cards`: `owner_id`, unique `slug`, `title`, `is_published`, `allow_contact_exchange`, theme settings
- `card_fields` / visibility flags: per-field public/private control
- `link_types` (lookup), `card_links`: `card_id`, `link_type_id`, `url`, `sort_order`, `is_visible`
- `event_types` (lookup), `card_events`: analytics events
- `contact_submissions`: name, phone, email, message, `consent_at`, hashed IP
- `notification_types` (lookup), `notifications`
- `credential_types` (lookup), `issuers`, `issuer_members`, `credentials`, `card_credentials`
- `job_seeker_profiles` (or columns on `profiles`): open-to-work status, roles, skills, education, CV file
- `app_versions`: latest APK version/URL for the in-app update check

---

## 6. Security rules (non-negotiable)

1. **RLS is enabled on every table.** No exceptions. New table = RLS policies in the same migration.
2. Owners can read/write only their own rows.
3. **The public never reads tables directly.** Public access goes only through `security definer` functions such as:
   - `get_public_card(slug)`: returns only published cards and only visible fields
   - `log_card_event(slug, event_type)`
   - `submit_contact(slug, ...)`: checks `allow_contact_exchange`, consent, and rate limits
4. `security definer` functions must set `search_path` explicitly and validate all inputs.
5. **The Supabase service-role key never appears in the Flutter app or the Astro client.** Only Edge Functions and server-side code may use it.
6. **Credential signing private keys live only in Supabase Vault / Edge Function secrets.** Never in the database tables, repo, or client.
7. No secrets committed. Use `.env` files (git-ignored) and provide `.env.example`.
8. Personal data: collect only what is needed, record consent, support deletion. Keep Zambia's Data Protection Act (2021) in mind.
9. **Every RLS policy and security-definer function gets pgTAP tests** in `supabase/tests/`.

---

## 7. Public site (Astro) rules

- Pages must be **fast on slow mobile data**: server-rendered HTML, minimal/no client JavaScript, compressed images, system fonts or a single small font.
- Every card page includes **Open Graph and Twitter meta tags** (name, title, photo) so links preview properly on WhatsApp and LinkedIn.
- **WhatsApp click-to-chat** is the most prominent contact action when a WhatsApp number is visible.
- Unpublished or missing cards return a friendly 404, never data.
- The site uses the **anon key only**, calling public RPC functions.

---

## 8. Verified credentials

- Follow the **W3C Verifiable Credentials Data Model**; encode as **JWT signed with Ed25519 (EdDSA)** using `jose`.
- Issuer public keys are published as **`did:web`** documents.
- Signing happens **only in Edge Functions**.
- `/verify/{id}` checks signature, expiry, and revocation (`revoked_at`) and shows Valid / Expired / Revoked clearly.
- v1 credential: **verified work email** (one-time code sent to the work email; XedCard issues the credential).

---

## 9. Coding conventions

### Flutter / Dart
- Follow `flutter_lints`; code must pass `flutter analyze` with no warnings.
- Prefer immutable models (`freezed` + `json_serializable` is acceptable if introduced consistently).
- All user-facing strings go through the l10n system (ARB files), never hardcoded.
- Handle loading, empty, and error states on every screen.
- Responsive layouts: must work on mobile screens and desktop web.

### TypeScript (Astro + Edge Functions)
- `strict` mode on. No `any` without a comment explaining why.
- Validate all incoming request data.

### SQL
- Lowercase keywords are fine; be consistent within a file.
- Comment non-obvious policies and functions.

### General
- Small, focused commits with clear messages (e.g. `feat(cards): enforce 3-card limit trigger`).
- No dead code, no commented-out blocks left behind.

---

## 10. Commands

```bash
# Supabase (local)
supabase start
supabase migration new <name>
supabase db reset              # re-apply migrations + seed
supabase test db               # run pgTAP tests
supabase functions serve

# Flutter
cd app
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter build web
flutter build apk --release

# Astro
cd web
npm install
npm run dev
npm run build
```

---

## 11. Environments

- Two Supabase projects: **`xedcard-dev`** and **`xedcard-prod`**. Never run experiments against prod.
- Config is read from environment variables; provide `.env.example` in `app/` and `web/`.
- Note: Supabase free-tier projects pause after inactivity. The prod demo must stay active.

---

## 12. Testing & CI

- **Database**: pgTAP tests for RLS, the 3-card limit, public functions, and rate limiting.
- **Flutter**: unit tests for repositories and providers; widget tests for key screens.
- **Astro**: at least a build check and tests for the vCard generator.
- **GitHub Actions** on every push/PR: `flutter analyze`, `flutter test`, `supabase test db`, Astro build. On tagged releases: build the signed APK and attach it to GitHub Releases.

---

## 13. How Claude should work in this repo

1. **Read this file and the relevant existing code before changing anything.**
2. **Provide complete files**, not partial snippets, when creating or rewriting files.
3. Work in **small, reviewable steps**. Finish one feature end to end (migration, RLS, tests, repository, UI) before starting another.
4. **Ask before**: changing the database schema in a way that alters existing tables, adding a dependency, adding a new service, or doing anything outside v1 scope.
5. After any schema change, also write/update the **pgTAP tests** and **`seed.sql`** where relevant.
6. Run (or state the commands to run) `flutter analyze`, tests, and `supabase test db` after changes.
7. Keep **README.md** up to date: setup steps, architecture overview, schema summary, screenshots placeholder, live demo link, and "design decisions" notes.
8. If a request conflicts with the security rules in section 6, **stop and explain** rather than work around them.
9. Prefer clarity over cleverness; this code will be read by recruiters and interviewers.

---

## 14. Build order

1. Repo setup, Supabase dev project, first migration (`profiles`, `cards`, `link_types`, `card_links`, RLS, 3-card trigger) + pgTAP tests
2. Flutter auth (sign up, verify email, log in, reset password) + profile with photo upload
3. Card CRUD, links, visibility, publish/unpublish
4. Astro public card page, `get_public_card`, Open Graph tags, vCard endpoint
5. QR (online + offline), WhatsApp card image, share flow → **deploy MVP (web + APK)**
6. Analytics events + dashboard
7. Contact exchange with consent, rate limiting, in-app notifications
8. Job-seeker mode
9. Verified work email credential + `/verify/{id}`
10. Email notifications, polish, Sentry, CI release pipeline
