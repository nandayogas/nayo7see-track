#!/data/data/com.termux/files/usr/bin/bash
# Nayo7See -Track — one-shot project bootstrap
# Usage: bash nayo7see-setup.sh

set -e
PROJECT="nayo7see-track"

echo "[+] Building project: $PROJECT"
rm -rf "$PROJECT"
mkdir -p "$PROJECT"/{app/api/{phone,email,ip,domain,username},lib,app/t/\[id\]}
mkdir -p "$PROJECT"/app/api/track/{create,collect,list}
mkdir -p "$PROJECT"/app/api/track/\[id\]

cd "$PROJECT"

# ─────────────────────── package.json
cat > package.json <<'EOF_pkg'
{
  "name": "nayo7see-track",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev",
    "build": "next build",
    "start": "next start"
  },
  "dependencies": {
    "next": "14.2.5",
    "react": "18.3.1",
    "react-dom": "18.3.1",
    "lucide-react": "0.400.0",
    "libphonenumber-js": "1.11.4"
  },
  "devDependencies": {
    "typescript": "5.4.5",
    "@types/node": "20.12.0",
    "@types/react": "18.3.0",
    "@types/react-dom": "18.3.0",
    "tailwindcss": "3.4.4",
    "postcss": "8.4.38",
    "autoprefixer": "10.4.19"
  }
}
EOF_pkg

# ─────────────────────── next.config.mjs
cat > next.config.mjs <<'EOF_nc'
/** @type {import('next').NextConfig} */
const nextConfig = { reactStrictMode: true };
export default nextConfig;
EOF_nc

# ─────────────────────── tsconfig.json
cat > tsconfig.json <<'EOF_ts'
{
  "compilerOptions": {
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "incremental": true,
    "plugins": [{ "name": "next" }],
    "paths": { "@/*": ["./*"] }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
EOF_ts

# ─────────────────────── tailwind.config.ts
cat > tailwind.config.ts <<'EOF_tw'
import type { Config } from "tailwindcss";
const config: Config = {
  content: ["./app/**/*.{ts,tsx}", "./components/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        bg: "#050810",
        panel: "#0a1018",
        border: "#1a2536",
        neon: "#00ffb2",
        accent: "#00d4ff",
        danger: "#ff3d5a",
      },
      animation: {
        "pulse-slow": "pulse 3s cubic-bezier(0.4,0,0.6,1) infinite",
      },
    },
  },
  plugins: [],
};
export default config;
EOF_tw

# ─────────────────────── postcss.config.mjs
cat > postcss.config.mjs <<'EOF_pc'
export default { plugins: { tailwindcss: {}, autoprefixer: {} } };
EOF_pc

# ─────────────────────── app/globals.css
cat > app/globals.css <<'EOF_css'
@tailwind base;
@tailwind components;
@tailwind utilities;

html, body { background: #050810; color: #c9d1d9; font-family: 'JetBrains Mono','Courier New',monospace; }
body {
  background-image:
    radial-gradient(circle at 50% 0%, rgba(0,212,255,0.08), transparent 60%),
    linear-gradient(rgba(0,255,178,0.03) 1px, transparent 1px),
    linear-gradient(90deg, rgba(0,255,178,0.03) 1px, transparent 1px);
  background-size: 100% 100%, 40px 40px, 40px 40px;
  min-height: 100vh;
}
::-webkit-scrollbar { width: 8px; height: 8px; }
::-webkit-scrollbar-track { background: #0a1018; }
::-webkit-scrollbar-thumb { background: #1a2536; border-radius: 4px; }
::-webkit-scrollbar-thumb:hover { background: #00ffb2; }
.glow { text-shadow: 0 0 10px rgba(0,255,178,0.55); }
.panel { background: rgba(10,16,24,0.85); backdrop-filter: blur(10px); border: 1px solid #1a2536; }
.inp {
  width: 100%; background: rgba(0,0,0,0.45); border: 1px solid #1a2536;
  border-radius: 0.5rem; padding: 0.75rem 1rem; color: #00ffb2;
  font-family: monospace; font-size: 0.875rem;
}
.inp:focus { outline: none; border-color: #00ffb2; }
.btn {
  background: #00ffb2; color: #050810; font-weight: 700; padding: 0.75rem 1.5rem;
  border-radius: 0.5rem; transition: background 0.15s; font-family: monospace;
  text-transform: uppercase; letter-spacing: 0.05em; font-size: 0.85rem;
}
.btn:hover { background: #00d4ff; }
.btn:disabled { opacity: 0.5; cursor: not-allowed; }
EOF_css

# ─────────────────────── app/layout.tsx
cat > app/layout.tsx <<'EOF_layout'
import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Nayo7See -Track",
  description: "OSINT & Device Intelligence",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
EOF_layout

# ─────────────────────── lib/store.ts
cat > lib/store.ts <<'EOF_store'
export type TrackHit = {
  ts: number;
  ip: string;
  ua: string;
  isCrawler: boolean;
  platform: string;
  screen: string;
  viewport: string;
  timezone: string;
  language: string;
  languages: string[];
  cores: number;
  memory: number;
  touch: boolean;
  canvas: string;
  webgl: { vendor: string; renderer: string };
  battery: { level: number; charging: boolean } | null;
  network: { effectiveType: string; downlink: number } | null;
  geo: { lat: number; lng: number; accuracy: number } | null;
  ipGeo: { country: string; region: string; city: string; isp: string; lat: number; lon: number } | null;
};

export type TrackSession = {
  id: string;
  createdAt: number;
  label: string;
  hits: TrackHit[];
};

const g = globalThis as unknown as { __nayo7?: Map<string, TrackSession> };
export const sessions: Map<string, TrackSession> =
  g.__nayo7 ?? (g.__nayo7 = new Map());

export function createSession(label: string): TrackSession {
  const id = Math.random().toString(36).slice(2, 10);
  const s: TrackSession = { id, createdAt: Date.now(), label, hits: [] };
  sessions.set(id, s);
  return s;
}

export function getSession(id: string) {
  return sessions.get(id);
}

export function addHit(id: string, hit: TrackHit): boolean {
  const s = sessions.get(id);
  if (!s) return false;
  s.hits.push(hit);
  if (s.hits.length > 50) s.hits = s.hits.slice(-50);
  return true;
}
EOF_store

# ─────────────────────── api/phone
cat > app/api/phone/route.ts <<'EOF_phone'
import { NextRequest, NextResponse } from "next/server";
import { parsePhoneNumber, isValidPhoneNumber } from "libphonenumber-js";

export const runtime = "nodejs";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const phone = String(body.phone ?? "").trim();
    if (!phone) return NextResponse.json({ error: "phone required" }, { status: 400 });

    let parsed;
    try {
      parsed = parsePhoneNumber(phone);
    } catch {
      return NextResponse.json({ valid: false, error: "parse_failed" }, { status: 200 });
    }
    const valid = isValidPhoneNumber(phone);

    let countryInfo = null;
    if (parsed.country) {
      try {
        const r = await fetch(
          `https://restcountries.com/v3.1/alpha/${parsed.country}?fields=name,region,subregion,capital,flags,languages,timezones,population`
        );
        if (r.ok) {
          const d = await r.json();
          countryInfo = {
            name: d.name?.common ?? null,
            region: d.region ?? null,
            subregion: d.subregion ?? null,
            capital: d.capital?.[0] ?? null,
            flag: d.flags?.png ?? null,
            population: d.population ?? null,
          };
        }
      } catch {}
    }

    return NextResponse.json({
      valid,
      input: phone,
      e164: parsed.number,
      international: parsed.formatInternational(),
      national: parsed.formatNational(),
      country: parsed.country ?? null,
      countryCallingCode: parsed.countryCallingCode ?? null,
      type: (() => { try { return parsed.getType?.() ?? null; } catch { return null; } })(),
      countryInfo,
    });
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
EOF_phone

# ─────────────────────── api/email
cat > app/api/email/route.ts <<'EOF_email'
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
EOF_email

# ─────────────────────── api/ip
cat > app/api/ip/route.ts <<'EOF_ip'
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
EOF_ip

# ─────────────────────── api/domain
cat > app/api/domain/route.ts <<'EOF_domain'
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
EOF_domain

# ─────────────────────── api/username
cat > app/api/username/route.ts <<'EOF_uname'
import { NextRequest, NextResponse } from "next/server";

export const runtime = "nodejs";

const PLATFORMS = [
  { name: "GitHub",     profile: (u: string) => `https://github.com/${u}`, check: (u: string) => `https://github.com/${u}` },
  { name: "Twitter/X",  profile: (u: string) => `https://x.com/${u}`, check: (u: string) => `https://x.com/${u}` },
  { name: "Instagram",  profile: (u: string) => `https://instagram.com/${u}`, check: (u: string) => `https://www.instagram.com/${u}/` },
  { name: "Reddit",     profile: (u: string) => `https://reddit.com/user/${u}`, check: (u: string) => `https://www.reddit.com/user/${u}/about.json` },
  { name: "TikTok",     profile: (u: string) => `https://tiktok.com/@${u}`, check: (u: string) => `https://www.tiktok.com/@${u}` },
  { name: "YouTube",    profile: (u: string) => `https://youtube.com/@${u}`, check: (u: string) => `https://www.youtube.com/@${u}` },
  { name: "Pinterest",  profile: (u: string) => `https://pinterest.com/${u}`, check: (u: string) => `https://www.pinterest.com/${u}/` },
  { name: "Twitch",     profile: (u: string) => `https://twitch.tv/${u}`, check: (u: string) => `https://www.twitch.tv/${u}` },
  { name: "Steam",      profile: (u: string) => `https://steamcommunity.com/id/${u}`, check: (u: string) => `https://steamcommunity.com/id/${u}` },
  { name: "GitLab",     profile: (u: string) => `https://gitlab.com/${u}`, check: (u: string) => `https://gitlab.com/${u}` },
];

async function checkOne(p: typeof PLATFORMS[number], u: string) {
  try {
    const ctrl = new AbortController();
    const t = setTimeout(() => ctrl.abort(), 8000);
    const r = await fetch(p.check(u), {
      redirect: "follow",
      headers: { "User-Agent": "Mozilla/5.0 (compatible; Nayo7See-Track/1.0)" },
      signal: ctrl.signal,
    });
    clearTimeout(t);
    return { name: p.name, profile: p.profile(u), status: r.status, exists: r.status === 200 };
  } catch {
    return { name: p.name, profile: p.profile(u), status: 0, exists: false };
  }
}

export async function POST(req: NextRequest) {
  try {
    const { username } = await req.json();
    if (!username || typeof username !== "string" || !/^[a-zA-Z0-9_.-]{1,40}$/.test(username)) {
      return NextResponse.json({ error: "invalid_username" }, { status: 400 });
    }
    const results = await Promise.all(PLATFORMS.map((p) => checkOne(p, username)));
    return NextResponse.json({ username, results });
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
EOF_uname

# ─────────────────────── api/track/create
cat > app/api/track/create/route.ts <<'EOF_create'
import { NextRequest, NextResponse } from "next/server";
import { createSession } from "@/lib/store";

export const runtime = "nodejs";

export async function POST(req: NextRequest) {
  try {
    const body = await req.json().catch(() => ({}));
    const s = createSession(String(body.label || "Untitled"));
    return NextResponse.json({ id: s.id, createdAt: s.createdAt });
  } catch (e: any) {
    return NextResponse.json({ error: e?.message ?? "unknown" }, { status: 500 });
  }
}
EOF_create

# ─────────────────────── api/track/collect (with crawler filter)
cat > app/api/track/collect/route.ts <<'EOF_collect'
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
EOF_collect

# ─────────────────────── api/track/list
cat > app/api/track/list/route.ts <<'EOF_list'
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
EOF_list

# ─────────────────────── api/track/[id]
cat > app/api/track/\[id\]/route.ts <<'EOF_id'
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
EOF_id

# ─────────────────────── app/t/[id]/page.tsx
cat > app/t/\[id\]/page.tsx <<'EOF_trackpage'
"use client";

import { useEffect } from "react";

export default function TrackPage({ params }: { params: { id: string } }) {
  useEffect(() => {
    const id = params.id;

    const canvasFp = (): string => {
      try {
        const c = document.createElement("canvas");
        c.width = 200; c.height = 50;
        const ctx = c.getContext("2d");
        if (!ctx) return "";
        ctx.textBaseline = "top";
        ctx.font = "14px Arial";
        ctx.fillStyle = "#f60";
        ctx.fillRect(125, 1, 62, 20);
        ctx.fillStyle = "#069";
        ctx.fillText("Nayo7See-FP", 2, 15);
        ctx.fillStyle = "rgba(102,204,0,0.7)";
        ctx.fillText("Nayo7See-FP", 4, 17);
        return c.toDataURL().slice(-64);
      } catch { return ""; }
    };

    const webglFp = (): { vendor: string; renderer: string } => {
      try {
        const c = document.createElement("canvas");
        const gl: any = c.getContext("webgl") || c.getContext("experimental-webgl");
        if (!gl) return { vendor: "", renderer: "" };
        const dbg = gl.getExtension("WEBGL_debug_renderer_info");
        return {
          vendor: dbg ? gl.getParameter(dbg.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR),
          renderer: dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
        };
      } catch { return { vendor: "", renderer: "" }; }
    };

    const getBattery = async () => {
      try {
        const b: any = await (navigator as any).getBattery?.();
        if (!b) return null;
        return { level: Math.round(b.level * 100), charging: !!b.charging };
      } catch { return null; }
    };

    const getNetwork = () => {
      const c: any = (navigator as any).connection;
      if (!c) return null;
      return { effectiveType: c.effectiveType ?? "", downlink: c.downlink ?? 0 };
    };

    const getGeo = () => new Promise<{ lat: number; lng: number; accuracy: number } | null>((resolve) => {
      if (!navigator.geolocation) return resolve(null);
      const timer = setTimeout(() => resolve(null), 9000);
      navigator.geolocation.getCurrentPosition(
        (pos) => {
          clearTimeout(timer);
          resolve({
            lat: pos.coords.latitude,
            lng: pos.coords.longitude,
            accuracy: Math.round(pos.coords.accuracy),
          });
        },
        () => { clearTimeout(timer); resolve(null); },
        { enableHighAccuracy: true, timeout: 9000, maximumAge: 0 }
      );
    });

    const collect = async () => {
      const [battery, geo] = await Promise.all([getBattery(), getGeo()]);
      const payload = {
        id,
        ua: navigator.userAgent,
        platform: (navigator as any).platform ?? "",
        screen: `${window.screen.width}x${window.screen.height}@${window.devicePixelRatio}x`,
        viewport: `${window.innerWidth}x${window.innerHeight}`,
        timezone: Intl.DateTimeFormat().resolvedOptions().timeZone,
        language: navigator.language,
        languages: navigator.languages ? Array.from(navigator.languages) : [navigator.language],
        cores: navigator.hardwareConcurrency ?? 0,
        memory: (navigator as any).deviceMemory ?? 0,
        touch: ("ontouchstart" in window) || navigator.maxTouchPoints > 0,
        canvas: canvasFp(),
        webgl: webglFp(),
        battery,
        network: getNetwork(),
        geo,
      };
      try {
        await fetch("/api/track/collect", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(payload),
        });
      } catch {}
    };

    collect();
    const retry = setTimeout(collect, 5000);
    return () => clearTimeout(retry);
  }, [params.id]);

  return (
    <div className="min-h-screen flex items-center justify-center p-6">
      <div className="panel rounded-xl p-8 max-w-md text-center">
        <div className="w-16 h-16 mx-auto mb-5 rounded-full border-2 border-neon flex items-center justify-center">
          <div className="w-8 h-8 rounded-full bg-neon animate-pulse-slow" />
        </div>
        <h1 className="text-xl text-neon glow mb-2">Securing Connection</h1>
        <p className="text-sm text-slate-400">Verifying your device...</p>
        <p className="text-xs text-slate-600 mt-4">If a location prompt appears, allow it to proceed.</p>
      </div>
    </div>
  );
}
EOF_trackpage

# ─────────────────────── app/page.tsx (dashboard)
cat > app/page.tsx <<'EOF_dash'
"use client";

import { useState, useEffect, useCallback } from "react";
import { Phone, Mail, Globe, Network, User, Radar, Loader2, MapPin, Cpu, Wifi, Battery, Copy, Check, Trash2, RefreshCw, Plus } from "lucide-react";

const TABS = [
  { id: "phone",    label: "PHONE",    icon: Phone },
  { id: "email",    label: "EMAIL",    icon: Mail },
  { id: "ip",       label: "IP",       icon: Globe },
  { id: "domain",   label: "DOMAIN",   icon: Network },
  { id: "username", label: "USERNAME", icon: User },
  { id: "tracker",  label: "TRACKER",  icon: Radar },
] as const;

type TabId = typeof TABS[number]["id"];

export default function Home() {
  const [tab, setTab] = useState<TabId>("phone");
  return (
    <div className="min-h-screen p-4 md:p-6 max-w-7xl mx-auto">
      <header className="mb-6">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-lg border border-neon flex items-center justify-center glow">
            <Radar className="w-6 h-6 text-neon" />
          </div>
          <div>
            <h1 className="text-2xl md:text-3xl text-neon glow font-bold tracking-wider">Nayo7See -Track</h1>
            <p className="text-xs text-slate-500 mt-1">OSINT &amp; Device Intelligence Platform · v1.0</p>
          </div>
        </div>
      </header>

      <nav className="flex flex-wrap gap-2 mb-6">
        {TABS.map((t) => {
          const Icon = t.icon;
          const active = tab === t.id;
          return (
            <button
              key={t.id}
              onClick={() => setTab(t.id)}
              className={`flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-bold tracking-wider transition-all ${
                active
                  ? "bg-neon text-black"
                  : "panel text-slate-400 hover:text-neon"
              }`}
            >
              <Icon className="w-4 h-4" />
              {t.label}
            </button>
          );
        })}
      </nav>

      <main>
        {tab === "phone"    && <PhoneIntel />}
        {tab === "email"    && <EmailIntel />}
        {tab === "ip"       && <IPIntel />}
        {tab === "domain"   && <DomainIntel />}
        {tab === "username" && <UsernameIntel />}
        {tab === "tracker"  && <Tracker />}
      </main>

      <footer className="mt-8 pt-4 border-t border-border text-xs text-slate-600 text-center">
        Nayo7See -Track · Device Intelligence &amp; OSINT
      </footer>
    </div>
  );
}

function Row({ k, v }: { k: string; v: any }) {
  if (v === null || v === undefined || v === "" || (Array.isArray(v) && v.length === 0)) return null;
  return (
    <div className="flex flex-col md:flex-row md:items-baseline gap-1 md:gap-4 py-1.5 border-b border-border/50 last:border-0">
      <span className="text-xs text-slate-500 uppercase tracking-wider md:w-44 shrink-0">{k}</span>
      <span className="text-sm text-neon font-mono break-all">{typeof v === "boolean" ? (v ? "yes" : "no") : String(v)}</span>
    </div>
  );
}

function usePost<T = any>(url: string) {
  const [loading, setLoading] = useState(false);
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<string | null>(null);
  const run = useCallback(async (body: any) => {
    setLoading(true); setError(null); setData(null);
    try {
      const r = await fetch(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
      });
      const j = await r.json();
      if (!r.ok) setError(j.error ?? `HTTP ${r.status}`);
      else setData(j);
    } catch (e: any) {
      setError(e?.message ?? "network_error");
    } finally {
      setLoading(false);
    }
  }, [url]);
  return { run, loading, data, error };
}

function PhoneIntel() {
  const [v, setV] = useState("");
  const { run, loading, data, error } = usePost("/api/phone");
  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">PHONE INTELLIGENCE</h2>
      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="+62 812 xxxx xxxx or 0812..." value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => e.key === "Enter" && v && run({ phone: v })} />
        <button className="btn" disabled={loading || !v} onClick={() => run({ phone: v })}>
          {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : "SCAN"}
        </button>
      </div>
      {error && <div className="text-danger text-sm mb-2">{error}</div>}
      {data && (
        <div>
          <Row k="Valid" v={data.valid} />
          <Row k="E.164" v={data.e164} />
          <Row k="International" v={data.international} />
          <Row k="National" v={data.national} />
          <Row k="Country" v={data.country} />
          <Row k="Calling Code" v={data.countryCallingCode ? "+" + data.countryCallingCode : null} />
          <Row k="Type" v={data.type} />
          {data.countryInfo && (
            <>
              <Row k="Country Name" v={data.countryInfo.name} />
              <Row k="Region" v={data.countryInfo.region} />
              <Row k="Subregion" v={data.countryInfo.subregion} />
              <Row k="Capital" v={data.countryInfo.capital} />
              <Row k="Population" v={data.countryInfo.population?.toLocaleString?.()} />
            </>
          )}
        </div>
      )}
    </section>
  );
}

function EmailIntel() {
  const [v, setV] = useState("");
  const { run, loading, data, error } = usePost("/api/email");
  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">EMAIL INTELLIGENCE</h2>
      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="target@example.com" value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => e.key === "Enter" && v && run({ email: v })} />
        <button className="btn" disabled={loading || !v} onClick={() => run({ email: v })}>
          {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : "SCAN"}
        </button>
      </div>
      {error && <div className="text-danger text-sm mb-2">{error}</div>}
      {data && (
        <div>
          <Row k="Email" v={data.email} />
          <Row k="Domain" v={data.domain} />
          <Row k="MX Records" v={data.mx?.map((m: any) => `${m.priority} ${m.exchange}`).join(", ")} />
          <Row k="Gravatar" v={data.gravatar?.exists ? "FOUND" : "none"} />
          {data.gravatar?.exists && <Row k="Gravatar URL" v={data.gravatar.url} />}
          {data.reputation && (
            <>
              <Row k="Reputation" v={data.reputation.reputation} />
              <Row k="Suspicious" v={data.reputation.suspicious} />
              <Row k="References" v={data.reputation.references} />
              <Row k="Profiles" v={data.reputation.details?.profiles?.join(", ")} />
              <Row k="Disposable" v={data.reputation.details?.disposable} />
              <Row k="Credentials Leaked" v={data.reputation.details?.credentials_leaked} />
              <Row k="Data Breach" v={data.reputation.details?.data_breach} />
              <Row k="Last Seen" v={data.reputation.details?.last_seen} />
              <Row k="Domain Exists" v={data.reputation.details?.domain_exists} />
            </>
          )}
        </div>
      )}
    </section>
  );
}

function IPIntel() {
  const [v, setV] = useState("");
  const { run, loading, data, error } = usePost("/api/ip");
  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">IP INTELLIGENCE</h2>
      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="8.8.8.8" value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => e.key === "Enter" && v && run({ ip: v })} />
        <button className="btn" disabled={loading || !v} onClick={() => run({ ip: v })}>
          {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : "SCAN"}
        </button>
      </div>
      {error && <div className="text-danger text-sm mb-2">{error}</div>}
      {data && !data.error && (
        <div>
          <Row k="IP" v={data.query} />
          <Row k="Country" v={`${data.country} (${data.countryCode})`} />
          <Row k="Region" v={data.regionName} />
          <Row k="City" v={data.city} />
          <Row k="ZIP" v={data.zip} />
          <Row k="Coordinates" v={data.lat != null ? `${data.lat}, ${data.lon}` : null} />
          <Row k="Timezone" v={data.timezone} />
          <Row k="ISP" v={data.isp} />
          <Row k="Org" v={data.org} />
          <Row k="AS" v={data.as} />
          <Row k="AS Name" v={data.asname} />
          <Row k="Reverse DNS" v={data.reverse} />
          <Row k="Mobile" v={data.mobile} />
          <Row k="Proxy/VPN" v={data.proxy} />
          <Row k="Hosting/DC" v={data.hosting} />
        </div>
      )}
    </section>
  );
}

function DomainIntel() {
  const [v, setV] = useState("");
  const { run, loading, data, error } = usePost("/api/domain");
  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">DOMAIN INTELLIGENCE</h2>
      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="example.com" value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => e.key === "Enter" && v && run({ domain: v })} />
        <button className="btn" disabled={loading || !v} onClick={() => run({ domain: v })}>
          {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : "SCAN"}
        </button>
      </div>
      {error && <div className="text-danger text-sm mb-2">{error}</div>}
      {data && (
        <div>
          <Row k="Domain" v={data.domain} />
          <Row k="A" v={data.a?.join(", ")} />
          <Row k="AAAA" v={data.aaaa?.join(", ")} />
          <Row k="CNAME" v={data.cname?.join(", ")} />
          <Row k="MX" v={data.mx?.map((m: any) => `${m.priority} ${m.exchange}`).join(", ")} />
          <Row k="NS" v={data.ns?.join(", ")} />
          <Row k="TXT" v={data.txt?.join(" | ")} />
          <Row k="Subdomains" v={data.subdomains?.length ? `${data.subdomains.length} found` : "none"} />
          {data.subdomains?.length > 0 && (
            <div className="mt-2 max-h-60 overflow-y-auto bg-black/30 rounded-lg p-3 border border-border">
              {data.subdomains.map((s: string, i: number) => (
                <div key={i} className="text-xs text-neon font-mono py-0.5">{s}</div>
              ))}
            </div>
          )}
        </div>
      )}
    </section>
  );
}

function UsernameIntel() {
  const [v, setV] = useState("");
  const { run, loading, data, error } = usePost("/api/username");
  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">USERNAME INTELLIGENCE</h2>
      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="username" value={v} onChange={(e) => setV(e.target.value)} onKeyDown={(e) => e.key === "Enter" && v && run({ username: v })} />
        <button className="btn" disabled={loading || !v} onClick={() => run({ username: v })}>
          {loading ? <Loader2 className="w-4 h-4 animate-spin" /> : "SCAN"}
        </button>
      </div>
      {error && <div className="text-danger text-sm mb-2">{error}</div>}
      {data && (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
          {data.results.map((r: any) => (
            <a key={r.name} href={r.profile} target="_blank" rel="noreferrer"
              className={`flex items-center justify-between p-3 rounded-lg border text-sm transition-all ${
                r.exists ? "border-neon bg-neon/5 hover:bg-neon/10" : "border-border opacity-50"
              }`}>
              <span className={r.exists ? "text-neon" : "text-slate-500"}>{r.name}</span>
              <span className="text-xs">{r.exists ? "FOUND" : "—"}</span>
            </a>
          ))}
        </div>
      )}
    </section>
  );
}

function Tracker() {
  const [label, setLabel] = useState("");
  const [sessions, setSessions] = useState<any[]>([]);
  const [activeId, setActiveId] = useState<string | null>(null);
  const [detail, setDetail] = useState<any>(null);
  const [copied, setCopied] = useState<string | null>(null);
  const [hideCrawler, setHideCrawler] = useState(false);

  const loadList = useCallback(async () => {
    try {
      const r = await fetch("/api/track/list", { cache: "no-store" });
      const j = await r.json();
      setSessions(j.sessions ?? []);
    } catch {}
  }, []);

  const loadDetail = useCallback(async (id: string) => {
    try {
      const r = await fetch(`/api/track/${id}`, { cache: "no-store" });
      const j = await r.json();
      setDetail(j.error ? null : j);
    } catch {}
  }, []);

  useEffect(() => {
    loadList();
    const t = setInterval(loadList, 3000);
    return () => clearInterval(t);
  }, [loadList]);

  useEffect(() => {
    if (!activeId) { setDetail(null); return; }
    loadDetail(activeId);
    const t = setInterval(() => loadDetail(activeId), 2000);
    return () => clearInterval(t);
  }, [activeId, loadDetail]);

  const create = async () => {
    const r = await fetch("/api/track/create", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ label: label || "Untitled" }),
    });
    const j = await r.json();
    if (j.id) {
      setActiveId(j.id);
      setLabel("");
      loadList();
    }
  };

  const del = async (id: string) => {
    await fetch(`/api/track/${id}`, { method: "DELETE" });
    if (activeId === id) setActiveId(null);
    loadList();
  };

  const copy = (text: string, key: string) => {
    navigator.clipboard.writeText(text).then(() => {
      setCopied(key);
      setTimeout(() => setCopied(null), 1500);
    });
  };

  const base = typeof window !== "undefined" ? window.location.origin : "";
  const hits = detail?.hits ? (hideCrawler ? detail.hits.filter((h: any) => !h.isCrawler) : detail.hits) : [];

  return (
    <section className="panel rounded-xl p-5">
      <h2 className="text-neon font-bold tracking-wider mb-4">DEVICE TRACKER</h2>
      <p className="text-xs text-slate-500 mb-4">
        Generate a link → send to target → when target opens it, device fingerprint + IP geolocation + GPS (with consent) is captured.
      </p>

      <div className="flex gap-2 mb-4">
        <input className="inp" placeholder="label (e.g. penipu-01)" value={label} onChange={(e) => setLabel(e.target.value)} />
        <button className="btn flex items-center gap-2" onClick={create}>
          <Plus className="w-4 h-4" /> CREATE
        </button>
      </div>

      <label className="flex items-center gap-2 text-xs text-slate-400 mb-4 cursor-pointer">
        <input type="checkbox" checked={hideCrawler} onChange={(e) => setHideCrawler(e.target.checked)} className="accent-neon" />
        Hide crawler hits (bot previews from email/Discord/IG/FB/WhatsApp)
      </label>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
        <div className="lg:col-span-1">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs text-slate-500 uppercase tracking-wider">Sessions</span>
            <button onClick={loadList} className="text-xs text-neon hover:underline flex items-center gap-1">
              <RefreshCw className="w-3 h-3" /> refresh
            </button>
          </div>
          <div className="space-y-2 max-h-96 overflow-y-auto">
            {sessions.length === 0 && <div className="text-xs text-slate-600">No sessions yet.</div>}
            {sessions.map((s) => (
              <div key={s.id} className={`p-3 rounded-lg border transition-all ${
                activeId === s.id ? "border-neon bg-neon/5" : "border-border hover:border-neon/50"
              }`}>
                <div className="flex items-center justify-between mb-1">
                  <button onClick={() => setActiveId(s.id)} className="text-sm text-neon font-bold text-left flex-1">
                    {s.label}
                  </button>
                  <button onClick={() => del(s.id)} className="text-danger hover:text-danger/80 p-1">
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
                <div className="text-xs text-slate-500 mb-2">
                  <span className="text-neon">{s.realHitCount ?? s.hitCount}</span> real · <span className="text-slate-600">{s.hitCount}</span> total
                  <br />{new Date(s.createdAt).toLocaleString()}
                </div>
                <div className="flex items-center gap-1">
                  <code className="text-[10px] text-slate-400 truncate flex-1">{base}/t/{s.id}</code>
                  <button onClick={() => copy(`${base}/t/${s.id}`, s.id)} className="text-neon hover:text-accent p-1">
                    {copied === s.id ? <Check className="w-3 h-3" /> : <Copy className="w-3 h-3" />}
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="lg:col-span-2">
          {!detail && (
            <div className="h-full flex items-center justify-center text-slate-600 text-sm p-8">
              Select a session to view captured device data.
            </div>
          )}
          {detail && (
            <div>
              <div className="flex items-center justify-between mb-3">
                <h3 className="text-neon font-bold">{detail.label}</h3>
                <span className="text-xs text-slate-500">{hits.length} hits · live</span>
              </div>
              {hits.length === 0 && (
                <div className="p-4 rounded-lg border border-dashed border-border text-sm text-slate-500">
                  No hits yet. Send the link to the target.
                </div>
              )}
              {hits.slice().reverse().map((h: any, idx: number) => (
                <div key={idx} className={`mb-3 p-4 rounded-lg border ${h.isCrawler ? "bg-black/20 border-border/50 opacity-60" : "bg-black/30 border-border"}`}>
                  <div className="flex items-center justify-between text-xs text-slate-500 mb-3">
                    <span>Hit #{hits.length - idx} · {new Date(h.ts).toLocaleString()}</span>
                    {h.isCrawler && <span className="text-danger">CRAWLER</span>}
                  </div>

                  <div className="grid md:grid-cols-2 gap-x-6">
                    <div>
                      <h4 className="text-xs text-accent uppercase tracking-wider mb-2 flex items-center gap-1"><MapPin className="w-3 h-3"/> Location</h4>
                      <Row k="IP" v={h.ip} />
                      {h.ipGeo && (
                        <>
                          <Row k="IP Country" v={h.ipGeo.country} />
                          <Row k="IP Region" v={h.ipGeo.region} />
                          <Row k="IP City" v={h.ipGeo.city} />
                          <Row k="ISP" v={h.ipGeo.isp} />
                          <Row k="IP Coords" v={`${h.ipGeo.lat}, ${h.ipGeo.lon}`} />
                        </>
                      )}
                      {h.geo ? (
                        <>
                          <Row k="GPS Lat" v={h.geo.lat} />
                          <Row k="GPS Lng" v={h.geo.lng} />
                          <Row k="GPS Accuracy" v={`±${h.geo.accuracy}m`} />
                          <div className="mt-2">
                            <a href={`https://www.google.com/maps?q=${h.geo.lat},${h.geo.lng}`} target="_blank" rel="noreferrer" className="text-xs text-accent hover:underline">
                              → Open in Google Maps
                            </a>
                          </div>
                        </>
                      ) : (
                        <div className="text-xs text-slate-600 mt-1">GPS: denied / unavailable</div>
                      )}
                    </div>
                    <div>
                      <h4 className="text-xs text-accent uppercase tracking-wider mb-2 flex items-center gap-1"><Cpu className="w-3 h-3"/> Device</h4>
                      <Row k="Platform" v={h.platform} />
                      <Row k="Screen" v={h.screen} />
                      <Row k="Viewport" v={h.viewport} />
                      <Row k="CPU Cores" v={h.cores || null} />
                      <Row k="Memory (GB)" v={h.memory || null} />
                      <Row k="Touch" v={h.touch} />
                      <Row k="Timezone" v={h.timezone} />
                      <Row k="Language" v={h.language} />
                      <Row k="Languages" v={h.languages?.join(", ")} />
                      <Row k="GPU Vendor" v={h.webgl?.vendor} />
                      <Row k="GPU Renderer" v={h.webgl?.renderer} />
                      <Row k="Canvas FP" v={h.canvas} />
                    </div>
                  </div>

                  <div className="mt-3">
                    <h4 className="text-xs text-accent uppercase tracking-wider mb-2 flex items-center gap-1"><Wifi className="w-3 h-3"/> Network</h4>
                    {h.network ? (
                      <Row k="Connection" v={`${h.network.effectiveType} · ${h.network.downlink} Mbps`} />
                    ) : <div className="text-xs text-slate-600">n/a</div>}
                  </div>

                  {h.battery && (
                    <div className="mt-3">
                      <h4 className="text-xs text-accent uppercase tracking-wider mb-2 flex items-center gap-1"><Battery className="w-3 h-3"/> Battery</h4>
                      <Row k="Level" v={`${h.battery.level}%`} />
                      <Row k="Charging" v={h.battery.charging} />
                    </div>
                  )}

                  <div className="mt-3">
                    <h4 className="text-xs text-accent uppercase tracking-wider mb-2">User-Agent</h4>
                    <div className="text-xs text-slate-400 font-mono break-all p-2 bg-black/40 rounded">{h.ua}</div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </section>
  );
}
EOF_dash

# ─────────────────────── .gitignore
cat > .gitignore <<'EOF_git'
node_modules
.next
out
.env*.local
vercel
.DS_Store
EOF_git

# ─────────────────────── README
cat > README.md <<'EOF_readme'
# Nayo7See -Track

OSINT & Device Intelligence Platform.

## Tools
- PHONE — phone number validation & country info
- EMAIL — MX lookup, Gravatar, reputation (emailrep.io)
- IP — geolocation, ISP, ASN, proxy/hosting flags
- DOMAIN — DNS records + subdomains via crt.sh
- USERNAME — 10 platform checks in parallel
- TRACKER — device fingerprint + IP geo + GPS (consent) via link

## Local dev
```bash
npm install
npm run dev