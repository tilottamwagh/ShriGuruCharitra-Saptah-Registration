# Shri Guru Charitra Saptah Registration

Next.js + TypeScript + Supabase PostgreSQL starter for the Marathi Guru Charitra Saptah registration form.

## Included
- Responsive Marathi form using the six visible Google Form questions.
- महिला daytime (8 AM–8 PM) and पुरुष nighttime (8 PM–8 AM) Prahar slots.
- 12 hourly slots per gender, 14 people capacity per slot.
- Availability refreshes every 15 seconds.
- PostgreSQL row lock inside `submit_saptah_registration` prevents the 15th registration, including concurrent attempts.
- NA does not consume a Prahar seat.
- Three independent Kendras: Akurdi, Bijalinagar and Ravet. Each Kendra has its own 14-seat capacity per gender and hourly slot.
- Cancellation function changes status to cancelled; availability counts only confirmed registrations, releasing the seat.
- Dockerfile and Compose for Coolify.

## Supabase setup
Project URL is preconfigured as `https://tuobvmxogkhbilvrscpj.supabase.co`.
Run `supabase/migrations/001_initial_schema.sql`, then `002_add_tenants.sql`, `003_add_akurdi_address.sql`, `004_add_more_addresses.sql` and `005_add_ravet_shinde_vasti_addresses.sql` in the Supabase SQL Editor. The migrations add Kendra-aware capacity and address options without modifying unrelated tables. Existing rows are assigned to `bijalinagar` by default; change those values before production if necessary. Back up production data and review all migrations before execution.

## Environment
Copy `.env.example` to `.env.local` and set:
- `SUPABASE_SECRET_KEY`: Supabase `sb_secret_...` key or legacy service_role key. Server-only; never expose to browser.
- `ADMIN_API_TOKEN`: generate with `openssl rand -hex 32`.
- Supabase URL and public app URL.

## Run locally
Node.js 22+:
```bash
npm install
cp .env.example .env.local
npm run dev
```
Open http://localhost:3000

## Docker
```bash
docker compose up -d --build
```
App port: 3000.

## Coolify
Create a Dockerfile-based application, set port 3000, configure the environment variables in Coolify, and map domain:
`shrigurucharitra-saptah-registration.tilottamwagh.com`
Point DNS to your Coolify server IP and enable HTTPS in Coolify.

## Important pre-launch items
- A basic token-protected admin page is available at `/admin`; it lists up to 1,000 records and allows cancellation. The token is sent in a request header and is not a substitute for a full Supabase Auth/RBAC implementation. Add stronger authentication, audit logging, pagination and CSV/Excel export before a high-volume public launch.
- Duplicate mobile-number policy is not enforced; decide whether one phone may register multiple family members.
- Confirm original form labels/options and whether NA is valid for both selections.
- No WhatsApp/SMS/email notification or Excel export is included.
- Availability UI polls every 15 seconds; final database capacity validation is atomic.
- Test 14 successes, 15th rejection, same clock hour for both genders, NA, and cancellation before public launch.
