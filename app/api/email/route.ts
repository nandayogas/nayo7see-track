import { NextRequest, NextResponse } from "next/server";
import dns from "dns/promises";
import crypto from "crypto";

export const runtime = "nodejs";

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export async function POST(req: NextRequest) {
  try {
    const { email } = await req.json();
    if (!email || typeof email !== "string" || !EMAIL_RE.test(email)) {
      return NextResponse.json({ error: "invalid_email" }, { status: 400 });
    }
    const domain = email.split("@")[1].toLowerCase();
    const out: any = { email, domain, mx: [], gravatar: null, reputation: null };

    try {
      const mx = await dns.resolveMx(domain);
      out.mx = mx.sort((a, b) => a.priority - b.priority).map((r) => ({
        exchange: r.exchange, priority: r.priority,
      }));
    } catch { out.mx = []; }

    const hash = crypto.createHash("md5").update(email.trim().toLowerCase()).digest("hex");
    out.gravatar = { hash, url: `https://www.gravatar.com/avatar/${hash}?d=404`, exists: false };
    try {
      const g = await fetch(out.gravatar.url, { method: "HEAD" });
      out.gravatar.exists = g.ok;
    } catch {}

    try {
      const r = await fetch(`https://emailrep.io/${encodeURIComponent(email)}`, {
        headers: { "User-Agent": "Nayo7See-Track/1.0" },
      });
      if (r.ok) {
        const d = await r.json();
        out.reputation = {
          reputation: d.reputation ?? null,
          suspicious: d.suspicious ?? null,
          references: d.references ?? null,
          details: d.details ?? null,
        };
      }
    } catch {}

    return NextResponse.json(out);
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
