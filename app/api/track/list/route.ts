import { NextResponse } from "next/server";
import { sessions } from "@/lib/store";

export const runtime = "nodejs";

export async function GET() {
  const list = Array.from(sessions.values())
    .map((s) => ({
      id: s.id,
      label: s.label,
      createdAt: s.createdAt,
      hitCount: s.hits.length,
      realHitCount: s.hits.filter((h) => !h.isCrawler).length,
    }))
    .sort((a, b) => b.createdAt - a.createdAt);
  return NextResponse.json({ sessions: list });
}
