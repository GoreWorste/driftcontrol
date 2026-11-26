import { useQuery } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';

export function DbaPerformancePage() {
  const { data, isLoading } = useQuery({
    queryKey: ['dba-performance'],
    queryFn: () => api<{
      slowQueries: { query: string; meanMs: number; calls: number; hitPct: number }[];
      unusedIndexes: { table: string; index: string; scans: number; size: string }[];
      tableBloat: { table: string; deadPct: number; lastVacuum: string }[];
    }>('/dba/performance'),
  });

  if (isLoading) return <div>Загрузка...</div>;

  return (
    <div className="space-y-6">
      <h2 className="font-display text-2xl font-bold">Производительность</h2>

      <Card title="Медленные запросы (pg_stat_statements)">
        <div className="space-y-3">
          {data?.slowQueries.map((q, i) => (
            <div key={i} className="p-3 rounded-lg bg-asphalt">
              <div className="font-mono text-xs text-muted mb-2 break-all">{q.query}</div>
              <div className="flex gap-4 text-sm tabular-nums">
                <span>avg: <strong>{q.meanMs} ms</strong></span>
                <span>calls: {q.calls}</span>
                <span>hit: {q.hitPct}%</span>
              </div>
            </div>
          ))}
        </div>
      </Card>

      <div className="grid md:grid-cols-2 gap-4">
        <Card title="Неиспользуемые индексы">
          {data?.unusedIndexes.map((idx) => (
            <div key={idx.index} className="flex justify-between p-2 text-sm border-t border-[var(--border)] first:border-0">
              <span className="font-mono text-xs">{idx.index}</span>
              <span className="text-muted">{idx.scans} scans · {idx.size}</span>
            </div>
          ))}
        </Card>
        <Card title="Раздутие таблиц">
          {data?.tableBloat.map((t) => (
            <div key={t.table} className="flex justify-between p-2 text-sm border-t border-[var(--border)] first:border-0">
              <span>{t.table}</span>
              <span className={`tabular-nums ${t.deadPct > 10 ? 'text-warning' : 'text-muted'}`}>{t.deadPct}% dead</span>
            </div>
          ))}
        </Card>
      </div>
    </div>
  );
}
