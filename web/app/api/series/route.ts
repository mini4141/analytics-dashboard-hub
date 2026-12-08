import { chQuery } from "@/lib/db";
import { log } from "@/lib/log";

export const dynamic = "force-dynamic";

// Events per minute from ClickHouse. ?name=error&range=15 (minutes)
export async function GET(req: Request) {
  const u = new URL(req.url);
  const name = u.searchParams.get("name") ?? "all";
  const range = Math.min(Math.max(Number(u.searchParams.get("range") ?? 15) || 15, 1), 720);
  const rows = await chQuery<{ t: string; c: string }>(
    `SELECT formatDateTime(toStartOfMinute(ts), '%H:%i') AS t, toString(count()) AS c FROM events
     WHERE ts > now64(3) - INTERVAL {r:UInt32} MINUTE AND ({n:String} = 'all' OR name = {n:String})
     GROUP BY toStartOfMinute(ts) ORDER BY toStartOfMinute(ts)`,
    { r: String(range), n: name },
  );
  const points = rows.map((r) => ({ t: r.t, c: Number(r.c) }));
  const total = points.reduce((a, p) => a + p.c, 0);
  log("series", { name, range, total });
  return Response.json({ points, total });
}
