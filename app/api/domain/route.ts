import { NextRequest, NextResponse } from "next/server";
import dns from "dns/promises";

export const runtime = "nodejs";

export async function POST(req: NextRequest) {
  try {
    const { domain } = await req.json();
    if (!domain || typeof domain !== "string") {
      return NextResponse.json({ error: "domain required" }, { status: 400 });
    }
    const clean = domain.replace(/^https?:\/\//, "").split("/")[0].toLowerCase();
    const out: any = { domain: clean };

    const [a, aaaa, mx, ns, txt, cname] = await Promise.allSettled([
      dns.resolve4(clean),
      dns.resolve6(clean),
      dns.resolveMx(clean),
      dns.resolveNs(clean),
      dns.resolveTxt(clean),
      dns.resolveCname(clean),
    ]);
    out.a = a.status === "fulfilled" ? a.value : [];
    out.aaaa = aaaa.status === "fulfilled" ? aaaa.value : [];
    out.mx = mx.status === "fulfilled" ? mx.value.map((r) => ({ exchange: r.exchange, priority: r.priority })) : [];
    out.ns = ns.status === "fulfilled" ? ns.value : [];
    out.txt = txt.status === "fulfilled" ? txt.value.map((v) => v.join("")) : [];
    out.cname = cname.status === "fulfilled" ? cname.value : [];

    try {
      const ctrl = new AbortController();
      const t = setTimeout(() => ctrl.abort(), 12000);
      const r = await fetch(`https://crt.sh/?q=%25.${encodeURIComponent(clean)}&output=json`, {
        headers: { "User-Agent": "Nayo7See-Track/1.0" },
        signal: ctrl.signal,
      });
      clearTimeout(t);
      if (r.ok) {
        const rows: any[] = await r.json();
        const subs = new Set<string>();
        rows.forEach((row) => String(row.name_value ?? "").split("\n").forEach((n) => subs.add(n.trim().toLowerCase())));
        out.subdomains = Array.from(subs).filter((s) => s.endsWith(clean)).sort().slice(0, 200);
      } else { out.subdomains = []; }
    } catch { out.subdomains = []; }

    return NextResponse.json(out);
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
