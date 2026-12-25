import { NextRequest, NextResponse } from "next/server";

export const runtime = "nodejs";

export async function POST(req: NextRequest) {
  try {
    const { ip } = await req.json();
    if (!ip || typeof ip !== "string") {
      return NextResponse.json({ error: "ip required" }, { status: 400 });
    }
    const r = await fetch(
      `http://ip-api.com/json/${encodeURIComponent(ip.trim())}?fields=status,message,country,countryCode,regionName,city,zip,lat,lon,timezone,isp,org,as,asname,reverse,mobile,proxy,hosting,query`
    );
    const d = await r.json();
    if (d.status !== "success") return NextResponse.json({ error: d.message ?? "lookup_failed", raw: d }, { status: 200 });
    return NextResponse.json(d);
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
