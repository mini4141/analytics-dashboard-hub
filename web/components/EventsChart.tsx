export type Point = { t: string; c: number };

export function EventsChart({ points }: { points: Point[] }) {
  const total = points.reduce((a, p) => a + p.c, 0);
  const max = Math.max(1, ...points.map((p) => p.c));
  const w = 640, h = 220, pad = 24;
  const bw = points.length ? (w - pad * 2) / points.length : 0;
  return (
    <svg viewBox={`0 0 ${w} ${h}`} role="img" aria-label="Events per minute" data-testid="events-chart" data-total={total} className="w-full rounded-lg border border-slate-200 bg-white">
      {points.map((p, i) => {
        const bh = ((h - pad * 2) * p.c) / max;
        return (
          <g key={p.t}>
            <rect x={pad + i * bw + 1} y={h - pad - bh} width={Math.max(bw - 2, 1)} height={bh} rx={2} className="fill-brand-500" />
            {points.length <= 20 && <text x={pad + i * bw + bw / 2} y={h - 8} textAnchor="middle" fontSize="9" className="fill-slate-500">{p.t}</text>}
          </g>
        );
      })}
      {!points.length && <text x={w / 2} y={h / 2} textAnchor="middle" className="fill-slate-400">No events in range</text>}
    </svg>
  );
}
