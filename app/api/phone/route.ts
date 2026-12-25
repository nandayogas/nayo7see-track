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
