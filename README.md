# POLYMARKET NEXT

A Tanzania-first, **demo-only** prediction-market learning platform. It uses virtual credits and has no real-money, crypto, cash-out, or blockchain functionality.

## Included in the repository
- Responsive Next.js 15 + TypeScript marketplace dashboard.
- Illustrative Tanzania and global YES/NO markets.
- Supabase email/password sign-up, sign-in, sign-out, and protected account page.
- Automatic 100,000 virtual-credit welcome wallet on account creation.
- Supabase Row Level Security for profiles, wallets, orders, positions, transactions, and markets.
- Server-side demo BUY API backed by a PostgreSQL transaction function.
- Wallet row locking, request idempotency, order/position/ledger writes in one database transaction.
- Seed fixtures with clearly illustrative probabilities.
- No client-side permission to directly change balances, positions, outcomes, or transaction history.

## Run locally
```bash
npm install
cp .env.example .env.local
npm run dev
```
Open http://localhost:3000.

## Supabase setup
1. Create a Supabase project.
2. Copy the project URL and anon/public key into `.env.local` as `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
3. Install and authenticate the Supabase CLI, then link this repository to your project.
4. Apply all migrations in order:
   ```bash
   supabase db push
   ```
   This applies:
   - `001_initial_schema.sql`: tables, signup wallet trigger, and RLS.
   - `002_atomic_demo_trading.sql`: atomic, authenticated virtual-credit BUY function.
   - `003_demo_market_fixtures.sql`: sample markets and illustrative starting prices.
5. In Supabase Auth settings, configure the site URL and allowed redirect URLs for your local and deployed domains. Enable email confirmation as desired.

Never put a Supabase service-role key in browser code, a `NEXT_PUBLIC_*` variable, or Git. The current app uses the anon key plus authenticated user session and RLS.

## Trading behaviour and current limitations
- Demo BUY orders require a signed-in account and an open seeded market.
- The database function atomically checks the wallet, calculates shares, records the order, updates the position, debits virtual credits, and writes a ledger transaction.
- Request IDs protect against accidental duplicate submissions.
- The homepage still displays illustrative example odds; they are not live predictions or verified probabilities.
- The homepage's portfolio panel is a temporary client view. The account page reads persisted positions from Supabase.
- SELL orders, settlement/payout, live market feeds, admin market creation/resolution, and leaderboard are not implemented yet.
- The app has not been connected to a Supabase project or deployed from this repository by this build step. Configure credentials and apply migrations before testing account or trade flows.

## Safety boundary
All credits are virtual, have no cash value, and cannot be deposited, withdrawn, transferred, or redeemed. No real-money wagering, payment rails, cryptocurrency, or blockchain are included.
