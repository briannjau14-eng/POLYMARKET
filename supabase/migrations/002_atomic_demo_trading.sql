-- Atomic demo-only BUY execution. No real funds or blockchain.
alter table public.demo_orders add column if not exists request_id uuid;
create unique index if not exists demo_orders_request_id_uidx on public.demo_orders(request_id) where request_id is not null;

create or replace function public.execute_demo_buy(
  p_market_id uuid,
  p_side text,
  p_amount_credits bigint,
  p_request_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_balance bigint;
  v_market public.markets%rowtype;
  v_yes_price numeric(5,4);
  v_price numeric(5,4);
  v_shares numeric(18,6);
  v_order_id uuid;
  v_existing public.demo_orders%rowtype;
  v_new_balance bigint;
begin
  if v_user_id is null then raise exception 'Sign in to place a demo order.'; end if;
  if p_side not in ('YES','NO') then raise exception 'Side must be YES or NO.'; end if;
  if p_amount_credits is null or p_amount_credits < 100 or p_amount_credits > 1000000 then
    raise exception 'Order amount must be between 100 and 1,000,000 demo credits.';
  end if;
  if p_request_id is null then raise exception 'Request ID is required.'; end if;

  select * into v_existing from public.demo_orders
    where request_id = p_request_id and user_id = v_user_id;
  if found then
    select balance into v_balance from public.demo_wallets where user_id = v_user_id;
    return jsonb_build_object('order_id',v_existing.id,'balance',v_balance,'shares',v_existing.shares,'price',v_existing.price,'replayed',true);
  end if;

  select * into v_market from public.markets where id = p_market_id for share;
  if not found or v_market.status <> 'open' then raise exception 'This market is not open for demo trading.'; end if;
  if v_market.closes_at is not null and v_market.closes_at <= now() then raise exception 'This market has closed.'; end if;

  select yes_probability into v_yes_price from public.market_history
    where market_id = p_market_id order by recorded_at desc limit 1;
  v_yes_price := coalesce(v_yes_price, 0.5000);
  v_price := case when p_side = 'YES' then v_yes_price else 1.0000 - v_yes_price end;
  if v_price <= 0 or v_price >= 1 then raise exception 'Market price is invalid.'; end if;
  v_shares := round(p_amount_credits::numeric / v_price, 6);

  select balance into v_balance from public.demo_wallets where user_id = v_user_id for update;
  if not found then raise exception 'Demo wallet not found.'; end if;
  if v_balance < p_amount_credits then raise exception 'Insufficient demo credits.'; end if;
  v_new_balance := v_balance - p_amount_credits;

  insert into public.demo_orders(user_id,market_id,side,action,price,shares,cost_credits,status,request_id)
    values(v_user_id,p_market_id,p_side,'BUY',v_price,v_shares,p_amount_credits,'filled',p_request_id)
    returning id into v_order_id;

  insert into public.demo_positions(user_id,market_id,side,shares,total_cost_credits)
    values(v_user_id,p_market_id,p_side,v_shares,p_amount_credits)
    on conflict(user_id,market_id,side) do update
      set shares = public.demo_positions.shares + excluded.shares,
          total_cost_credits = public.demo_positions.total_cost_credits + excluded.total_cost_credits,
          updated_at = now();

  update public.demo_wallets set balance = v_new_balance, updated_at = now() where user_id = v_user_id;
  insert into public.demo_transactions(user_id,order_id,transaction_type,amount_credits,balance_after,description)
    values(v_user_id,v_order_id,'BUY',-p_amount_credits,v_new_balance,'Demo market purchase');

  return jsonb_build_object('order_id',v_order_id,'balance',v_new_balance,'shares',v_shares,'price',v_price,'replayed',false);
end;
$$;

revoke all on function public.execute_demo_buy(uuid,text,bigint,uuid) from public, anon;
grant execute on function public.execute_demo_buy(uuid,text,bigint,uuid) to authenticated;
