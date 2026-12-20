import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";

export async function POST(request: Request) {
  const supabase = await createClient();
  const { data: { user }, error: authError } = await supabase.auth.getUser();
  if (authError || !user) return NextResponse.json({ error: "Sign in before placing a demo order." }, { status: 401 });

  let body: { marketId?: string; side?: string; amount?: number; requestId?: string };
  try { body = await request.json(); } catch { return NextResponse.json({ error: "Invalid request body." }, { status: 400 }); }
  if (!body.marketId || !/^[0-9a-f-]{36}$/i.test(body.marketId)) return NextResponse.json({ error: "A valid market ID is required." }, { status: 400 });
  if (body.side !== "YES" && body.side !== "NO") return NextResponse.json({ error: "Choose YES or NO." }, { status: 400 });
  if (!Number.isSafeInteger(body.amount) || Number(body.amount) < 100 || Number(body.amount) > 1000000) return NextResponse.json({ error: "Amount must be 100–1,000,000 virtual credits." }, { status: 400 });
  if (!body.requestId || !/^[0-9a-f-]{36}$/i.test(body.requestId)) return NextResponse.json({ error: "A valid request ID is required." }, { status: 400 });

  const { data, error } = await supabase.rpc("execute_demo_buy", {
    p_market_id: body.marketId,
    p_side: body.side,
    p_amount_credits: body.amount,
    p_request_id: body.requestId,
  });
  if (error) return NextResponse.json({ error: error.message }, { status: 400 });
  return NextResponse.json({ result: data });
}
