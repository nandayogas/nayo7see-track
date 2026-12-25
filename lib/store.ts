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
