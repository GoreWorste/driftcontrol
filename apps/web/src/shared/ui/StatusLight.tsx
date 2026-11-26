export function StatusLight({ ok, label, value }: { ok: boolean; label: string; value: string | number }) {
  return (
    <div className="flex items-center gap-3 p-3 rounded-lg bg-asphalt">
      <div className={`w-3 h-3 rounded-full ${ok ? 'bg-success' : 'bg-danger'}`} />
      <div className="flex-1">
        <div className="text-sm text-muted">{label}</div>
        <div className="font-medium tabular-nums">{value}</div>
      </div>
    </div>
  );
}
