import Link from "next/link";
import { signIn } from "../auth/actions";

export default async function LoginPage({ searchParams }: { searchParams: Promise<{ error?: string; message?: string }> }) {
  const params = await searchParams;
  return <main className="auth-wrap"><section className="auth-card"><Link className="brand" href="/">POLYMARKET <span style={{color:"#a995ff"}}>NEXT</span></Link><p className="eyebrow">WELCOME BACK</p><h1>Sign in</h1><p className="muted">Access your virtual wallet and demo portfolio.</p>{params.error && <p role="alert" className="notice">{params.error}</p>}{params.message && <p className="notice">{params.message}</p>}<form action={signIn} className="auth-form"><label>Email<input name="email" type="email" autoComplete="email" required /></label><label>Password<input name="password" type="password" autoComplete="current-password" required /></label><button className="primary" type="submit">Sign in</button></form><p className="muted">New here? <Link href="/signup">Create an account</Link></p><Link href="/">← Back to markets</Link></section></main>;
}
