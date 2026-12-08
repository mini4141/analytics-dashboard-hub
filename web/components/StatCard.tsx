export function StatCard({ label, value, id }: { label: string; value: string | number; id?: string }) {
  return (
    <div className="rounded-lg border border-slate-200 bg-white p-4 shadow-sm">
      <div className="text-xs uppercase tracking-wide text-slate-500">{label}</div>
      <div className="mt-1 text-2xl font-semibold" data-testid={id}>{value}</div>
    </div>
  );
}
