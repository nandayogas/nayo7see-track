import { NextRequest, NextResponse } from "next/server";
import { getSession, sessions } from "@/lib/store";

export const runtime = "nodejs";

export async function GET(_req: NextRequest, { params }: { params: { id: string } }) {
  const s = getSession(params.id);
  if (!s) return NextResponse.json({ error: "not_found" }, { status: 404 });
  return NextResponse.json(s);
}

export async function DELETE(_req: NextRequest, { params }: { params: { id: string } }) {
  sessions.delete(params.id);
  return NextResponse.json({ ok: true });
}
