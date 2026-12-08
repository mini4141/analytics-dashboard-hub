import { log } from "@/lib/log";

export const dynamic = "force-dynamic";

// Demo helper: posts a batch of events to the Go ingest service (default 1,000 errors).
export async function POST(req: Request) {
  const body = (await req.json().catch(() => ({}))) as { count?: number; name?: string };
  const count = Math.min(body.count ?? 1000, 5000);
  const name = body.name ?? "error";
  const events = Array.from({ length: count }, () => ({ source: "simulate", name, value: 1 }));
  const res = await fetch(`${process.env.INGEST_URL}/events`, {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ events }), cache: "no-store",
  });
  log("simulate", { count, name, status: res.status });
  return Response.json(await res.json(), { status: res.status });
}
