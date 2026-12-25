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
