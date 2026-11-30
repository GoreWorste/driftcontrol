import { useQuery } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { QueryError, QueryLoader } from '../../shared/ui/QueryState';

export function DbaPerformancePage() {
  const { data, isLoading, isError } = useQuery({
    queryKey: ['dba-performance'],
    queryFn: () => api<{
      unusedIndexes: { table: string; index: string; scans: number; size: string }[];
      tableBloat: { table: string; deadPct: number; lastVacuum: string | null }[];
    }>('/dba/performance'),
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError />;

  return (
    <div className="space-y-6">
      <h2 className="font-display text-2xl font-bold">Производительность</h2>

      <div className="grid md:grid-cols-2 gap-4">
        <Card title="Индексы без зарегистрированных сканирований">
          {data.unusedIndexes.map((idx) => (
            <div key={idx.index} className="flex justify-between p-2 text-sm border-t border-[var(--border)] first:border-0">
              <span className="font-mono text-xs">{idx.index}</span>
              <span className="text-muted">{idx.size}</span>
            </div>
          ))}
          {!data.unusedIndexes.length && <p className="text-sm text-muted">Таких индексов нет.</p>}
        </Card>
        <Card title="Оценка доли мёртвых версий строк">
          {data.tableBloat.map((t) => (
            <div key={t.table} className="flex justify-between p-2 text-sm border-t border-[var(--border)] first:border-0">
              <span>{t.table}</span>
              <span className={`tabular-nums ${t.deadPct > 10 ? 'text-warning' : 'text-muted'}`}>{t.deadPct}%</span>
            </div>
          ))}
        </Card>
      </div>
    </div>
  );
}
