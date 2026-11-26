import { useQuery } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { PageHeader } from '../../shared/ui/PageHeader';
import { StatusLight } from '../../shared/ui/StatusLight';
import { QueryLoader, QueryError } from '../../shared/ui/QueryState';
import { ChartCard } from '../../shared/charts/ChartCard';
import { BarChartWidget } from '../../shared/charts/BarChartWidget';

export function DbaHealthPage() {
  const { data, isLoading, isError } = useQuery({
    queryKey: ['dba-health'],
    queryFn: () => api<{
      status: string;
      tableCounts: Record<string, number>;
      thresholds: Record<string, { value: number; threshold: number; ok: boolean }>;
    }>('/dba/health'),
  });

  const { data: dash } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: () => api<{ dba?: { metrics: Record<string, { value: number }[]> } }>('/dashboard/stats'),
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError />;

  const tableData = Object.entries(data.tableCounts).map(([name, value]) => ({ name, value }));
  const connData = (dash?.dba?.metrics.active_connections ?? []).map((m, i) => ({ name: `T${i + 1}`, value: m.value }));

  return (
    <div className="space-y-6">
      <PageHeader
        title="Здоровье БД"
        subtitle="Мониторинг PostgreSQL — только метаданные"
        action={(
          <a
            href="http://localhost:8080"
            target="_blank"
            rel="noreferrer"
            className="inline-flex items-center justify-center rounded-xl border border-[var(--border)] px-4 py-2.5 text-sm font-medium text-ink transition hover:border-brand/50 hover:text-brand"
          >
            Открыть Adminer
          </a>
        )}
      />

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        {Object.entries(data.thresholds).map(([key, t]) => (
          <StatusLight
            key={key}
            ok={t.ok}
            label={key === 'cacheHitRatio' ? 'Cache Hit Ratio' : key === 'activeConnections' ? 'Соединения' : 'Лаг репликации'}
            value={key === 'replicationLag' ? `${t.value} ms` : key === 'cacheHitRatio' ? `${t.value}%` : t.value}
          />
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <ChartCard title="Строки в таблицах">
          <BarChartWidget data={tableData} />
        </ChartCard>
        {connData.length > 0 && (
          <ChartCard title="Активные соединения">
            <BarChartWidget data={connData} color="#818CF8" />
          </ChartCard>
        )}
      </div>

      <p className="text-xs text-muted">
        АБД видит только количество строк, не их содержимое.
      </p>
    </div>
  );
}
