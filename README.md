# BIGSHOR – Life, Connected

Events, ticketing and networking for India, in one app. This repository holds the MVP:
a Flutter app for attendees (with organizer check-in), a public website, an admin dashboard,
and a Supabase backend that does the booking, payments and privacy rules.

The full product and technical plan is in the
[BIGSHOR Product & Technical Blueprint](https://claude.ai/artifact/Wuu5fym6RcutE5X8ekXYzZ).
See [docs/README.md](docs/README.md) for how the code maps to it.

## What's here

| Folder | What it is |
| --- | --- |
| `supabase/migrations` | Database tables, row-level security, and the booking, refund, payout, check-in and networking logic |
| `supabase/functions` | Edge Functions: Razorpay checkout and webhook, ticket QR, scanning, refunds, payouts, news sync, account deletion |
| `supabase/tests` | Database tests that act as real users (27 scenarios) |
| `apps/customer_mobile` | Flutter app: Home, Explore, Tickets, Connect, Profile, event pages, checkout, saved events, notifications, settings, scanner |
| `apps/public_web` | Next.js public site: searchable events and shareable event pages |
| `apps/admin_web` | Next.js admin: event review, reports, organizer checks, people, refunds, payouts, activity log |
| `packages/core` | Settings, errors, formatting, links and on-device preferences, shared by every Flutter app |
| `packages/design_system` | Theme, fonts and reusable widgets |
| `packages/shared_models` | Data classes |
| `packages/api_client` | How the apps reach the server: Supabase today, the Firebase API from milestone 2 |
| `packages/localization` | Every word the apps show: screen text in `lib/l10n/app_en.arb` (run `flutter gen-l10n` there after a change), help and guides generated from `packages/content` |
| `backend` | The Firebase and Cloud SQL foundation. Not deployed; see [backend/README.md](backend/README.md) |
| `packages/design-tokens` | Colours, spacing and type in one JSON file, generated into Dart and CSS |
| `scripts` | Test runners (database tests, 500-buyer oversell test) |

## How booking works

1. The app calls `checkout-create`. The database reserves the seats (`create_order_with_hold`) for 10 minutes and works out the price, promo discount, 2.5% convenience fee and 18% GST on the fee.
2. Razorpay takes the payment in the app.
3. Razorpay's webhook calls `razorpay-webhook`, which verifies the signature and marks the order paid. This is the only path that issues tickets, and it is safe to receive twice.
4. Unpaid holds are released every minute. A late payment after a hold expired gets tickets only if seats are still free; otherwise it is refunded automatically.
5. Tickets carry a signed QR code. Staff scan it with the app; each ticket checks in once.

Money is stored as whole paise (integers) everywhere.

## Run it locally

You need Docker, the [Supabase CLI](https://supabase.com/docs/guides/cli), Node 22, Deno 2 and Flutter (stable).

```bash
supabase start                      # local Postgres, auth, storage and API, with seed data
npm install
npm run tokens                      # regenerate design tokens after editing tokens.json

# Website and admin
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321 NEXT_PUBLIC_SUPABASE_ANON_KEY=<key from supabase start> npm run dev -w @bigshor/web
# same variables, then: npm run dev -w @bigshor/admin   (port 3001)

# App
cd apps/customer_mobile
cp config/development.example.json config/development.json   # then paste the key
flutter run --dart-define-from-file=config/development.json
```

Seed accounts (local only): Asha owns the organizer "Bangalore Builders", Ravi and Meera are attendees,
and one admin account. The seed has a startup mixer, a comedy night and a free community meetup (to try booking without Razorpay).

## Local secrets

Secrets are never committed. Put Edge Function secrets in `supabase/functions/` in a local
environment file for `supabase functions serve`, and in the Supabase dashboard for hosted projects:

| Variable | Used for |
| --- | --- |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Creating orders, refunds and transfers |
| `RAZORPAY_WEBHOOK_SECRET` | Verifying the payment webhook |
| `TICKET_QR_SECRET` | Signing ticket QR codes (a long random string) |
| `CRON_SECRET` | Lets scheduled jobs call the refund, payout and news functions |
| `NEWS_WP_URL` | The news site to sync articles from |

Supabase provides `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` to functions itself.
The app and website only ever get the public (anon or publishable) key. The website also reads the optional
`NEXT_PUBLIC_SITE_URL` (default `https://bigshor.com`) for its sitemap and link previews.

## Tests

```bash
scripts/test-db.sh                  # 27 database scenarios against a throwaway database
scripts/test-concurrency.sh         # 500 parallel buyers for 100 seats: never oversells
cd supabase/functions && deno check */index.ts && deno test _shared/
flutter pub get                     # once, from the top folder: sets up every Dart package
dart run melos run analyze
dart run melos run test
npm test -w @bigshor/web
npm run build:web && npm run build:admin
```

CI runs all of these on every pull request (`.github/workflows/ci.yml`).

## Assumptions to confirm

These were decided by default during setup. Each one is easy to change.

1. **News comes from a WordPress site** at `news.bigshor.com`, synced every 15 minutes. If the newsroom uses something else, only `supabase/functions/news-sync` changes.
2. **Seed data, not real organizers.** The organizers, events and people in `supabase/seed.sql` are made up for local development and are never loaded into production.
3. **Tax figures are placeholders until a CA confirms them**: 18% GST on the convenience fee, 0.1% TDS under section 194-O on organizer payouts, 8% commission. They live in `platform_settings`, so changing them needs no code change.
4. **Security functions were checked on the first hosted deploy (2026-12-03).** Booking and refund functions run as the database owner so they can update stock. On the hosted preview project a signed-in buyer could reserve seats and see only their own order, as locally. The Supabase security advisor then led to `20261203000600_private_helpers.sql`, which moves the row-level security helpers out of the public API.
5. **Razorpay Route** pays organizers (linked accounts). Organizers must complete Razorpay KYC before selling paid tickets; unverified organizers can run free events only.
6. **Sign-in** is phone OTP in the app and email link in the admin dashboard. Google sign-in is configured off until the client ids exist.

## Not in the MVP yet

Reader view for news, push notifications, the organizer event editor in the app (organizers use
the Supabase dashboard for now), and PostHog analytics. The blueprint lists the order these come in.

The December 2026 round of 100 changes is listed in [docs/100-improvements.md](docs/100-improvements.md).
