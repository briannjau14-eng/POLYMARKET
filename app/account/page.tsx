import Link from "next/link";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { signOut } from "../auth/actions";

export default async function AccountPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const [{ data: profile }, { data: wallet }, { data: positions }] = await Promise.all([
    supabase.from("profiles").select("username,display_name").eq("id", user.id).maybeSingle(),
    supabase.from("demo_wallets").select("balance").eq("user_id", user.id).maybeSingle(),
    supabase.from("demo_positions").select("id,side,shares,total_cost_credits,markets(question,category)").eq("user_id", user.id).order("updated_at", { ascending: false }),
  ]);
  return <main className="shell account-page"><header className="topbar"><Link className="brand" href="/">POLYMARKET <span style={{color:"#a995ff"}}>NEXT</span></Link><form action={signOut}><button className="chip" type="submit">Sign out</button></form></header><p className="eyebrow">YOUR ACCOUNT</p><h1>Welcome, {profile?.display_name || profile?.username || user.email}</h1><p className="muted">Demo-only account · No real-money balance</p><section className="account-balance"><small>AVAILABLE VIRTUAL CREDITS</small><strong>{Number(wallet?.balance ?? 0).toLocaleString()} credits</strong></section><h2>Your positions</h2>{!positions?.length ? <div className="market muted">No demo positions yet. <Link href="/#markets">Explore markets</Link>.</div> : <div className="markets">{positions.map((position) => { const market = Array.isArray(position.markets) ? position.markets[0] : position.markets; return <article className="market" key={position.id}><span className="tag">{market?.category || "Market"}</span><h3>{market?.question || "Prediction market"}</h3><p className="muted">{position.side} · {Number(position.shares).toFixed(3)} shares</p><strong>{Number(position.total_cost_credits).toLocaleString()} credits invested</strong></article>; })}</div>}<p className="notice">All credits and positions are simulated. They have no cash value and cannot be deposited, withdrawn, or redeemed.</p></main>;
}
