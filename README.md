# ENVIRO MVP starter — IronPixel Tech
A React JavaScript + Vite consumer/merchant interface, Express API and PostgreSQL/PostGIS schema. Read docs/ENVIRO_COPILOT_MASTER_PROMPT.md first. This is a runnable engineering starter, not a completed production application or approved payment integration.

## Deployment and database safety
Netlify can host the built React client, but this project also requires a separately hosted Express API and an HTTPS same-origin `/api` reverse proxy. Deploying the client alone does not provide the API. Supabase supplies PostgreSQL; it does not automatically run this project's SQL when GitHub changes.

PostGIS must be available in the database. Do not initialize a database containing existing application data without first inspecting it and taking a backup. The supplied Supabase project was initialized and smoke-tested; a repeatable migration runner and comprehensive integration tests remain outstanding. On a new Supabase database, `db/001_schema.sql`, `db/003_m1_directory.sql`, and `db/004_restrict_direct_access.sql` need to run in that order in one transaction, after removing each file's outer `BEGIN`/`COMMIT`; executing them separately can temporarily expose application tables to browser roles. The restriction migration enables RLS with no browser access policies and revokes direct access from `anon` and `authenticated`; the Express database role must be authorized separately. Do not expose the database connection string or service credentials in the client or GitHub.

For a TLS-verified Supabase connection, obtain the project's root certificate from its dashboard, keep it outside version control, and set `DATABASE_SSL_CA` in `server/.env` to the certificate path. Remove `sslmode` and certificate parameters from `DATABASE_URL` when using this setting; the server verifies the certificate and hostname. The current development setup uses a privileged database role, not the least-privilege role required for production.

Email verification and password-recovery requests are disabled until an email provider is configured and the workflows are tested. Do not use real customer data or treat this starter as production-ready before completing the security and integration gates in `docs/STATUS.md`.

## Start on your PC
Install current Node.js LTS and npm, Git and Docker Desktop (or provision a disposable Postgres database with PostGIS). Extract ZIP and open this folder in VS Code. Run:
```bash
npm ci
npm run dev
```
Open http://localhost:5173. Without a database in development, the frontend shows a clearly labelled interactive demo (fictional businesses, sample offers and analytics). No real transactions or alerts. Demo catalogue/drafts and saved offers persist in local browser storage. Changing demo catalogue does not publish to demo feed.

For the live development API, copy .env.example to server/.env, then:
```bash
docker compose up -d db
npm run dev
```
Set DATABASE_URL if using other local database. Docker init runs db/001_schema.sql only on a new data volume. Do not delete an existing volume without a backup. Optional seed db/002_dev_seed.sql is fictional; never use it in production. To apply only to a disposable development DB after schema initialization:
```bash
docker compose exec -T db psql -U enviro -d enviro < db/002_dev_seed.sql
```
In PowerShell, use Get-Content -Raw db/002_dev_seed.sql | docker compose exec -T db psql -U enviro -d enviro instead. The frontend switches to live data when API health confirms DB connection. Business registration, catalogue additions and promotion drafts use actual backend; branch creation, hours and review currently require API calls. Public live data is empty until verified branches exist. No mock records in normal production build. For a standalone demo production build explicitly set VITE_DEMO=true at build time. For real deployment use a vetted HTTPS same-origin reverse proxy for /api, then serve client/dist (and configure APP_ORIGIN). Do not expose development Vite or SQL port publicly.

## Commands
```bash
npm test
npm run build
npm run dev
```
Use npm run start for API only; client dist must be hosted separately behind the configured same-origin proxy. Server binds to loopback by design. In containers adjust trusted network binding and TLS architecture deliberately. .env.example lists placeholders only; card checkout remains disabled. Never commit server/.env.

## Current API surface
- GET /api/health
- POST /api/auth/register, /api/auth/login, /api/logout; GET /api/me
- GET /api/discover?q=...&category=...&lat=...&lng=...&radius=10000&openOnly=true
- POST /api/discover (privacy-safe discovery request; coordinates remain in the request body)
- GET /api/businesses/:id
- POST /api/search/interpret (optional AI, fallback otherwise)
- GET /api/merchant/businesses, POST /api/merchant/businesses
- POST /api/merchant/:id/branches, PUT /api/merchant/:id/branches/:branch/hours
- GET/POST /api/merchant/:id/catalogue, GET/POST /api/merchant/:id/posts
- POST /api/merchant/:id/posts/:post/submit
- POST /api/events, GET /api/merchant/:id/analytics
- GET/PUT /api/preferences, GET /api/billing/options
- GET /api/admin/review, POST /api/admin/posts/:id/decision, POST /api/admin/businesses/:id/publish
All state-changing requests require Origin exactly matching APP_ORIGIN, including local dev. Session cookie is issued on successful registration/login. Validate actual integration with a disposable database before using it. Use proper audited admin provisioning/MFA for launch; starter only includes admin flag and review route, no public admin provisioning.

## Implemented and not implemented
Implemented in starter: responsive discovery UI, categories, radius/open filters, local explicit browser location, offer and merchant detail, saved items on device, preferences UI, demo business analytics and workspace, live auth and business/catalogue/post creation, first-party PostGIS spatial query, optional AI filter interpretation with keyword fallback, merchant membership permissions, manual payment instruction configuration, simple aggregate event counting. Schema anticipates notifications, campaigns, payments and creative services. See docs/STATUS.md.

Not implemented/production-ready: native apps, background geofencing, real push, full map/area selector, live merchant onboarding/edit/delete forms, verification evidence, admin UI, full content publishing UI, live media upload/transcoding/player, real payment checkout/invoices and reconciliation, creative booking, ad delivery/budget accounting, real competition management, synced saves/preferences UI, full product result UX, user email verification/recovery, MFA, business invitation roles UI, analytics fraud/unique reach, backups/operations, production security review, privacy legal review. No inventory at launch. Demo forms don't represent published real businesses. Plans and E prices are hypotheses. Shown manual bank/MoMo values are only configuration, not a payment processor.

## Tests
Node unit tests cover local password hashing, session token hashing/cookie parse, search fallback and AI intent validation. React build compiles through Vite. PostGIS live integration and browser visual/interaction test remain launch gates. Use docs master prompt with Copilot to implement in small milestones, not a single giant overwrite.

## Sources
See master brief section 12. Keep provider documentation verified during implementation. Configure no card/payment account until confirmed eligible.
