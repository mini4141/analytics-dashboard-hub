import type { Filters } from "@/state/filters";

const NAMES = ["all", "page_view", "signup", "error"];
const RANGES = [15, 60, 180];

export function FilterBar({ value, onName, onRange }: { value: Filters; onName: (n: string) => void; onRange: (m: number) => void }) {
  return (
    <div className="flex gap-3 text-sm">
      <label className="flex items-center gap-1">Event
        <select aria-label="Event" className="rounded border border-slate-300 bg-white px-2 py-1" value={value.name} onChange={(e) => onName(e.target.value)}>
          {NAMES.map((n) => <option key={n}>{n}</option>)}
        </select>
      </label>
      <label className="flex items-center gap-1">Range
        <select aria-label="Range" className="rounded border border-slate-300 bg-white px-2 py-1" value={value.rangeMinutes} onChange={(e) => onRange(Number(e.target.value))}>
          {RANGES.map((m) => <option key={m} value={m}>{m} min</option>)}
        </select>
      </label>
    </div>
  );
}
