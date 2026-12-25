import { NextRequest, NextResponse } from "next/server";
import { addHit } from "@/lib/store";

export const runtime = "nodejs";

const CRAWLER_UA = [
  "GoogleImageProxy", "YahooMailProxy", "Outlook-iOS", "Outlook-Android",
  "Discordbot", "TelegramBot", "WhatsApp", "facebookexternalhit",
  "Twitterbot", "Slackbot", "LinkedInBot", "SkypeUriPreview",
  "Instagram", "Googlebot", "bingbot", "Applebot", "TelegramBot",
];

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const { id, ...fp } = body;
    if (!id) return NextResponse.json({ error: "id required" }, { status: 400 });

    const ua = String(fp.ua ?? "");
    const isCrawler = CRAWLER_UA.some((c) => ua.includes(c));

    const ip =
      req.headers.get("x-forwarded-for")?.split(",")[0].trim() ||
      req.headers.get("x-real-ip") ||
      "";

    let ipGeo = null;
    if (ip) {
      try {
        const r = await fetch(
          `http://ip-api.com/json/${encodeURIComponent(ip)}?fields=status,country,regionName,city,isp,lat,lon`
        );
        const d = await r.json();
        if (d.status === "success") {
          ipGeo = { country: d.country, region: d.regionName, city: d.city, isp: d.isp, lat: d.lat, lon: d.lon };
        }
      } catch {}
    }

    const hit = {
      ts: Date.now(),
      ip,
      ua,
      isCrawler,
      platform: String(fp.platform ?? ""),
      screen: String(fp.screen ?? ""),
      viewport: String(fp.viewport ?? ""),
      timezone: String(fp.timezone ?? ""),
      language: String(fp.language ?? ""),
      languages: Array.isArray(fp.languages) ? fp.languages : [],
      cores: Number(fp.cores) || 0,
      memory: Number(fp.memory) || 0,
      touch: !!fp.touch,
      canvas: String(fp.canvas ?? ""),
      webgl: fp.webgl ?? { vendor: "", renderer: "" },
      battery: fp.battery ?? null,
      network: fp.network ?? null,
      geo: fp.geo ?? null,
      ipGeo,
    };

    if (!addHit(id, hit)) return NextResponse.json({ error: "session_not_found" }, { status: 404 });
    return NextResponse.json({ ok: true, isCrawler });
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
