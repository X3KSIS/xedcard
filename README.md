# XedCard

> **Your identity. Your network. One digital card.**

A verified digital identity for Zambian students, graduates and professionals. It works on WhatsApp, and even without internet.

XedCard is a free platform for creating up to three digital business cards. Each card can be shared as a web link, a QR code, a WhatsApp-ready image, or an offline QR code that carries the contact details directly. Anyone can view a published card in a browser, without installing the app or creating an account.

**Live demo:** _coming soon_

## Screenshots

_Coming soon._

## Progress

| # | Milestone | Status |
|---|---|---|
| 1 | Repo setup, first migrations (`profiles`, `cards`, `link_types`, `card_links`), RLS, 3-card trigger, pgTAP tests, CI | ✅ Done |
| 2 | Flutter auth (sign up, verify email, log in, reset password) + profile with photo upload | 🚧 In progress: profile editor UI done |
| 3 | Card CRUD, links, visibility, publish/unpublish | ⏳ Not started |
| 4 | Astro public card page, `get_public_card`, Open Graph tags, vCard endpoint | ⏳ Not started |
| 5 | Online + offline QR, WhatsApp card image, share flow, deploy MVP (web + APK) | ⏳ Not started |
| 6 | Analytics events + dashboard | ⏳ Not started |
| 7 | Contact exchange with consent, rate limiting, in-app notifications | ⏳ Not started |
| 8 | Job-seeker mode | ⏳ Not started |
| 9 | Verified work email credential + `/verify/{id}` | ⏳ Not started |
| 10 | Email notifications, polish, Sentry, CI release pipeline | ⏳ Not started |

### Done so far in step 2

- Profile editor screen: name, title, location, bio, phone, WhatsApp and contact email, with validation that mirrors the database constraints.
- Live card preview that updates as you type, with WhatsApp as the primary action. Side-by-side on desktop, stacked on phones.
- Material 3 theme (light and dark) and ARB-based localisation; every UI string lives in `app/lib/l10n/app_en.arb`.
- Unit tests for validation and widget tests for the screen, including phone and desktop layout checks.

### Next up

- Connect Supabase: auth screens and a profile repository behind Riverpod providers.
- go_router with real web URLs.
- Photo upload to the `avatars` storage bucket.
- Before the first public APK: replace the placeholder application ID (`com.example.xedcard`) and set up a release signing key.

## Repository layout

```
xedcard/
├── app/        # Flutter app: card editor and dashboard (Web + Android APK)
├── web/        # Astro public site: server-rendered card pages (/c/{slug})
└── supabase/   # Database migrations, Edge Functions and pgTAP tests
```

## Architecture overview

| Layer | Technology |
|---|---|
| Card editor app | Flutter (Dart), Riverpod, go_router |
| Public card pages | Astro (SSR, TypeScript) on Cloudflare Pages |
| Database & auth | Supabase (PostgreSQL, Auth, Storage, Realtime) |
| Server logic | Postgres functions/triggers, Supabase Edge Functions (Deno) |
| Verified credentials | W3C Verifiable Credentials as Ed25519-signed JWTs, `did:web` |
| CI/CD | GitHub Actions |

The public never reads database tables directly. Every table has Row Level Security enabled, and public access goes only through `security definer` functions that return published cards and visible fields only.

## Database schema summary

| Table | Purpose |
|---|---|
| `profiles` | One row per user (1:1 with `auth.users`), created automatically on sign-up. Name, title, bio, photo path and contact details (phone, WhatsApp, email, location) |
| `cards` | A user's digital cards: unique `slug`, publish state, contact-exchange toggle, theme. Max 3 per user, enforced by trigger |
| `link_types` | Lookup table of supported link kinds (website, LinkedIn, GitHub...), seeded by migration |
| `card_links` | Links shown on a card, with ordering and visibility |

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) (stable)
- [Supabase CLI](https://supabase.com/docs/guides/cli) and Docker (for the local database)
- Node.js 20+ (for the Astro site)

### Database

```bash
supabase start        # start local Supabase (needs Docker)
supabase db reset     # apply migrations + seed.sql
supabase test db      # run pgTAP tests
```

`supabase db reset` loads `supabase/seed.sql`, which creates a demo account for local development: `demo@xedcard.test` / `password123`.

### Flutter app

```bash
cd app
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

To build and install the Android APK on a connected phone:

```bash
flutter build apk --release
flutter install --release
```

The Android build is pinned to NDK `30.0.16248370` (see `app/android/app/build.gradle.kts`). Install it with the Android SDK Manager if it is missing.

## Design decisions

- **Lookup tables instead of Postgres enums.** Categories such as link types can be added with a data change instead of a schema migration, and they can carry metadata (labels, icons, sort order).
- **Business rules live in the database.** The 3-card limit is a trigger, so no client (app, script or API call) can bypass it.
- **No direct public table access.** Visitors read cards only through `security definer` functions, which keeps private fields private even if a policy is misconfigured.
- **Not on the Play Store.** The Android app is shipped as a signed APK on GitHub Releases, with an in-app update check.
- **Localisation from day one.** All UI text goes through ARB files, so Bemba and Nyanja can be added later without touching widget code.
- **Validation mirrors the database.** The app checks the same rules as the `profiles` check constraints (lengths count Unicode code points, like Postgres `char_length`) so users see friendly errors, while the database stays the final authority.
