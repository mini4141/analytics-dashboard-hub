import { chQuery } from "@/lib/db";

export const dynamic = "force-dynamic";

// Event counts per name straight from ClickHouse (used by the smoke test and the proof).
export async function GET() {
  const rows = await chQuery<{ name: string; n: string }>("SELECT name, toString(count()) AS n FROM events GROUP BY name ORDER BY name");
  return Response.json({ events: rows.map((r) => ({ name: r.name, count: Number(r.n) })) });
}
