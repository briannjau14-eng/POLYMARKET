-- POLYMARKET NEXT: demo-only data model
-- Apply with Supabase CLI: supabase db push
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.markets (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  question text not null,
  description text,
  category text not null default 'Tanzania',
  status text not null default 'draft' check (status in ('draft','open','closed','resolved','cancelled')),
  closes_at timestamptz,
  resolution_source text,
  outcome text check (outcome in ('YES','NO','VOID')),
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((status <> 'resolved') or outcome is not null)
);

create table if not exists public.demo_wallets (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  balance bigint not null default 100000 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.demo_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  market_id uuid not null references public.markets(id),
  side text not null check (side in ('YES','NO')),
  action text not null default 'BUY' check (action in ('BUY','SELL')),
  price numeric(5,4) not null check (price > 0 and price < 1),
  shares numeric(18,6) not null check (shares > 0),
  cost_credits bigint not null check (cost_credits > 0),
  status text not null default 'filled' check (status in ('filled','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.demo_positions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  market_id uuid not null references public.markets(id),
  side text not null check (side in ('YES','NO')),
  shares numeric(18,6) not null default 0 check (shares >= 0),
  total_cost_credits bigint not null default 0 check (total_cost_credits >= 0),
  updated_at timestamptz not null default now(),
  unique(user_id, market_id, side)
);

create table if not exists public.demo_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  order_id uuid references public.demo_orders(id),
  transaction_type text not null check (transaction_type in ('WELCOME_CREDIT','BUY','SELL','SETTLEMENT','ADJUSTMENT')),
  amount_credits bigint not null,
  balance_after bigint not null check (balance_after >= 0),
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.market_history (
  id bigint generated always as identity primary key,
  market_id uuid not null references public.markets(id) on delete cascade,
  yes_probability numeric(5,4) not null check (yes_probability > 0 and yes_probability < 1),
  recorded_at timestamptz not null default now()
);

create index if not exists markets_status_category_idx on public.markets(status, category);
create index if not exists demo_orders_user_created_idx on public.demo_orders(user_id, created_at desc);
create index if not exists demo_positions_user_idx on public.demo_positions(user_id);
create index if not exists transactions_user_created_idx on public.demo_transactions(user_id, created_at desc);
create index if not exists market_history_market_time_idx on public.market_history(market_id, recorded_at desc);

-- Create a profile and its one-time demo wallet when a user signs up.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, username, display_name)
  values (new.id, nullif(new.raw_user_meta_data ->> 'username',''), nullif(new.raw_user_meta_data ->> 'display_name',''));
  insert into public.demo_wallets (user_id, balance) values (new.id, 100000);
  insert into public.demo_transactions (user_id, transaction_type, amount_credits, balance_after, description)
  values (new.id, 'WELCOME_CREDIT', 100000, 100000, 'Initial demo credits');
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_polymarket on auth.users;
create trigger on_auth_user_created_polymarket
after insert on auth.users for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.markets enable row level security;
alter table public.demo_wallets enable row level security;
alter table public.demo_orders enable row level security;
alter table public.demo_positions enable row level security;
alter table public.demo_transactions enable row level security;
alter table public.market_history enable row level security;

-- Public visitors can see open/closed/resolved markets and public price history.
create policy "Public can read non-draft markets" on public.markets
for select using (status <> 'draft');
create policy "Public can read market history" on public.market_history
for select using (true);

-- Authenticated users can read their own account and demo activity only.
create policy "Users read own profile" on public.profiles
for select to authenticated using (auth.uid() = id);
create policy "Users read own demo wallet" on public.demo_wallets
for select to authenticated using (auth.uid() = user_id);
create policy "Users read own demo orders" on public.demo_orders
for select to authenticated using (auth.uid() = user_id);
create policy "Users read own demo positions" on public.demo_positions
for select to authenticated using (auth.uid() = user_id);
create policy "Users read own demo transactions" on public.demo_transactions
for select to authenticated using (auth.uid() = user_id);

-- Intentionally no client-side write policies for balances, orders, positions,
-- transactions, market outcomes, or admin roles. Trade execution and resolution
-- must be implemented as trusted server-side atomic operations with authorization.
