export function Button({ children, onClick, variant = "primary" }: { children: React.ReactNode; onClick?: () => void; variant?: "primary" | "ghost" }) {
  const styles = variant === "primary" ? "bg-brand-500 text-white hover:bg-brand-600" : "border border-slate-300 bg-white text-slate-700 hover:bg-slate-100";
  return (
    <button type="button" onClick={onClick} className={`rounded-md px-3 py-1.5 text-sm font-medium ${styles}`}>
      {children}
    </button>
  );
}
