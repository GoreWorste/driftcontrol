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
      databaseRole: string;
      metrics: Record<string, { value: number; unit: string }>;
      tableCounts: Record<string, number>;
      thresholds: Record<string, { value: number; threshold: number; ok: boolean }>;
      replication: { mode: 'standalone' | 'standby' | 'primary'; connectedReplicas: number };
    }>('/dba/health'),
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError />;

  const tableData = Object.entries(data.tableCounts).map(([name, value]) => ({ name, value }));
  const replicationMode = { standalone: 'Отдельный сервер', standby: 'Сервер реплики', primary: 'Основной сервер' };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Здоровье БД"
        subtitle={`Подключение PostgreSQL под ролью ${data.databaseRole}`}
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
            label={key === 'cacheHitRatio' ? 'Попадания в кэш' : 'Соединения'}
            value={key === 'cacheHitRatio' ? `${t.value}%` : t.value}
          />
        ))}
        <StatusLight ok={data.status === 'healthy'} label="Объём базы" value={`${data.metrics.db_size_mb.value.toFixed(1)} МБ`} />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <ChartCard title="Оценка числа строк по статистике PostgreSQL">
          <BarChartWidget data={tableData} />
        </ChartCard>
        <ChartCard title="Репликация">
          <p className="text-sm">{replicationMode[data.replication.mode]}</p>
          <p className="mt-2 text-sm text-muted">Подключённых реплик: {data.replication.connectedReplicas}</p>
        </ChartCard>
      </div>
    </div>
  );
}
