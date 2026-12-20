# POLYMARKET NEXT

A Tanzania-first, demo-only prediction-market prototype.

## Current prototype
- Next.js App Router + TypeScript
- Responsive dark fintech dashboard
- Illustrative Tanzania and global markets
- YES/NO demo order simulation
- Browser-session virtual balance (100,000 credits)
- Local portfolio view

**Important:** This is a frontend prototype. Prices and example questions are illustrative. Orders and balances are local UI state only; they are not persisted, shared between users, or connected to real funds or an exchange.

## Run locally

```bash
npm install
npm run dev
```

Open http://localhost:3000.

## Supabase setup (next backend stage)
1. Create a Supabase project.
2. Copy `.env.example` to `.env.local` and fill in the project URL and anon key.
3. Install the Supabase CLI and link your project.
4. Apply `supabase/migrations/001_initial_schema.sql` with `supabase db push`.

The migration creates profiles, one-time 100,000-credit demo wallets, markets, orders, positions, transaction history, and market price history. Row-level security is enabled. Client-side balance/order writes are deliberately blocked; actual execution must be implemented as trusted atomic server-side operations.

## Planned next steps
1. Supabase project connection and authentication.
2. Server-side atomic demo wallet and order execution.
3. Market lifecycle, admin moderation, and audited resolution.
4. Persistent portfolio, market history, and leaderboard.
5. Automated tests and Vercel deployment.

## Safety boundary
No real-money deposits, withdrawals, cash-out, cryptocurrency, or blockchain functionality is included. Keep the product demo-only until legal and compliance requirements have been independently reviewed.
