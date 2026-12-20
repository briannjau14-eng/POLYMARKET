import Link from "next/link";
import { signUp } from "../auth/actions";

export default async function SignupPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const params = await searchParams;
  return <main className="auth-wrap"><section className="auth-card"><Link className="brand" href="/">POLYMARKET <span style={{color:"#a995ff"}}>NEXT</span></Link><p className="eyebrow">START WITH VIRTUAL CREDITS</p><h1>Create account</h1><p className="muted">New accounts receive 100,000 demo credits. No deposits or real-money trading.</p>{params.error && <p role="alert" className="notice">{params.error}</p>}<form action={signUp} className="auth-form"><label>Username<input name="username" minLength={3} maxLength={24} autoComplete="username" required /></label><label>Email<input name="email" type="email" autoComplete="email" required /></label><label>Password<input name="password" type="password" minLength={8} autoComplete="new-password" required /></label><button className="primary" type="submit">Create demo account</button></form><p className="muted">Already registered? <Link href="/login">Sign in</Link></p><Link href="/">← Back to markets</Link></section></main>;
}
