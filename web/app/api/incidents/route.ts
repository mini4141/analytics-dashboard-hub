import { pg } from "@/lib/db";

export const dynamic = "force-dynamic";

export async function GET() {
  const { rows } = await pg().query("SELECT id, rule, opened_at, status, count FROM incidents ORDER BY id DESC LIMIT 20");
  return Response.json({ incidents: rows });
}
