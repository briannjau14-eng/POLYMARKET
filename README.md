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

## Planned next steps
1. Supabase schema, authentication, and row-level security.
2. Server-side atomic demo wallet and order execution.
3. Market lifecycle, admin moderation, and audited resolution.
4. Persistent portfolio, market history, and leaderboard.
5. Automated tests and deployment.

## Safety boundary
No real-money deposits, withdrawals, cash-out, cryptocurrency, or blockchain functionality is included. Keep the product demo-only until legal and compliance requirements have been independently reviewed.
