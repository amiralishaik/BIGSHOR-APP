# Architecture decisions

Approved by Amir on 23 December 2026 with the BIGSHOR Super App Plan. A changed decision gets a new entry that
names the one it replaces.

1. **Cloud SQL for PostgreSQL holds people, bookings, money and the audit log.** The rules against overselling and
   the access rules already work there. Firestore would mean rewriting them. Cost: a second database to run.
2. **Firestore holds the feed, chat, notifications and public copies.** They need live updates and offline use.
3. **Apps reach PostgreSQL only through one API.** It checks the Firebase token and App Check, then acts as that
   person inside a transaction, so row-level security still applies underneath.
4. **The API's login has no rights until it takes a role.** A query that forgets to is refused, not over-trusted.
5. **People keep their UUID.** Firebase accounts link to it in `private.firebase_accounts`. They are never matched by
   email or phone, because that could hand one person's tickets to another.
6. **Firebase SQL Connect is not the main path.** Its raw SQL was in preview when we looked, in December 2026.
7. **Mumbai (`asia-south1`).** A Firestore database can never change region.
8. **Customer and provider apps are separate, on shared packages.** Next.js stays for public pages and admin.
9. **Payments sit behind an adapter, and there is no wallet.** A licensed gateway holds and splits the money.
10. **One Dart workspace, run by Melos.** Every Dart package shares one `pubspec.lock`, so apps cannot drift onto
    different library versions. Packages may only depend downwards: apps, then `design_system` and `api_client`, then
    `core`, then `shared_models`, then `localization`.
11. **`supabase/` stays where it is until milestone 2.** The live preview project deploys from it. `backend/database`
    reads the same migrations, so there is one copy.
12. **Words on screen are messages in `packages/localization`, read through `words`.** Another language is a new
    `app_xx.arb`; missing messages fall back to English. `words` is global so that prices, dates and errors, which have
    no screen of their own, can use it. The app sets it from the phone's language. A page that is already open keeps
    its old words until it is drawn again. Still English only: the help and guide text, dates and numbers, and a few
    phrases put together from parts, such as refund windows. What a report says to moderators is stored in English on
    purpose.
