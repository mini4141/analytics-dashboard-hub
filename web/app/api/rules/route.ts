import { pg } from "@/lib/db";

export const dynamic = "force-dynamic";

export async function GET() {
  const { rows } = await pg().query("SELECT id, name, event_name, threshold, window_seconds FROM rules ORDER BY id");
  return Response.json({ rules: rows });
}
