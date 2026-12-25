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
