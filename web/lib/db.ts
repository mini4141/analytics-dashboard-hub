import { Pool } from "pg";

const g = globalThis as unknown as { pool?: Pool };

export function pg(): Pool {
  g.pool ??= new Pool({
    connectionString: process.env.PG_URL,
    max: 4,
    ssl: process.env.PG_SSL === "true" ? { rejectUnauthorized: false } : undefined,
  });
  return g.pool;
}

export async function chQuery<T>(query: string, params: Record<string, string> = {}): Promise<T[]> {
  const q = new URLSearchParams({ query: `${query} FORMAT JSON` });
  for (const [k, v] of Object.entries(params)) q.set(`param_${k}`, v);
  const auth = Buffer.from(`${process.env.CLICKHOUSE_USER ?? "default"}:${process.env.CLICKHOUSE_PASSWORD ?? ""}`).toString("base64");
  const res = await fetch(`${process.env.CLICKHOUSE_URL}/?${q}`, { method: "POST", headers: { Authorization: `Basic ${auth}` }, cache: "no-store" });
  if (!res.ok) throw new Error(`clickhouse ${res.status}: ${await res.text()}`);
  return ((await res.json()) as { data: T[] }).data;
}
