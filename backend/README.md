# Backend

The Google Cloud and Firebase side of BIGSHOR. The app still runs on `supabase/`; nothing here is deployed yet.

| Folder | What it holds |
| --- | --- |
| `functions` | The API, TypeScript on Cloud Functions |
| `database` | What Cloud SQL needs around the existing migrations, and the tests for it |
| `firestore_rules`, `storage_rules` | What apps may read and write directly |
| `firestore_indexes` | Firestore indexes |

Until the move is finished, `supabase/migrations` stays the only copy of the schema. Both sides read it.

## Run the tests

You need Node 24, Java 25 and PostgreSQL 16 with PostGIS. No Firebase account is needed: the default project,
`demo-bigshor`, only works with emulators and cannot reach a real one.

```sh
cd backend/functions && npm ci
npm run check && npm test     # types, then the API without a database
npm run test:rules            # Firestore and Storage rules, in the emulators

cd ../.. && export DATABASE_URL=postgres://postgres:postgres@localhost:5432/postgres
backend/database/test.sh      # all scenarios, on a database owned by a login without superuser rights
```

`npm run test:db` checks the API's database access. It needs a database left behind by `test.sh --keep`; the
`backend` job in `.github/workflows/backend.yml` shows the steps.

## Settings of the API

| Name | Meaning |
| --- | --- |
| `DATABASE_URL` | Secret Manager. The `bigshor_api` login, never the owner |
| `APP_CHECK` | `enforce` in production, `monitor` while watching traffic |
| `ALLOWED_ORIGINS` | Websites that may call the API, separated by commas |

The API refuses to start when one of the first two is missing or misspelled.

## Not done yet

- Real Firebase projects and a Cloud SQL instance, so nothing has been tried on Google Cloud itself.
- Request limits, and every endpoint except `GET /v1/health` and `GET /v1/me`.
- Schedules. `pg_cron` jobs become Cloud Scheduler jobs with the features that need them.
