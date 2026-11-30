import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Badge } from '../../shared/ui/Badge';
import { Button } from '../../shared/ui/Button';
import { QueryError, QueryLoader } from '../../shared/ui/QueryState';

export function DbaMaintenancePage() {
  const qc = useQueryClient();
  const [table, setTable] = useState('applications');
  const { data, isLoading, isError } = useQuery({
    queryKey: ['dba-maintenance'],
    queryFn: () => api<{
      jobs: { id: string; jobName: string; status: string; message?: string; startedAt: string; finishedAt?: string }[];
      scheduler: { extension: string; installed: boolean };
      allowedTables: string[];
    }>('/dba/maintenance'),
  });
  const schema = useQuery({
    queryKey: ['dba-schema'],
    queryFn: () => api<{
      migrations: { name: string; startedAt: string; finishedAt: string | null; rolledBackAt: string | null }[];
      partitions: { parentTable: string; partitionTable: string; partitionBound: string }[];
    }>('/dba/schema'),
  });
  const run = useMutation({
    mutationFn: () => api('/dba/maintenance', { method: 'POST', body: JSON.stringify({ operation: 'VACUUM_ANALYZE', table }) }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['dba-maintenance'] }),
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError />;

  return (
    <div className="space-y-6">
      <h2 className="font-display text-2xl font-bold">Обслуживание</h2>

      <Card title="Планировщик обслуживания">
        <p className="text-sm text-muted">{data.scheduler.extension} · {data.scheduler.installed ? 'установлен' : 'отсутствует на сервере'}</p>
      </Card>

      <Card title="Ручное обслуживание">
        <p className="text-sm text-muted mb-3">PostgreSQL проверяет право MAINTAIN перед VACUUM ANALYZE.</p>
        <div className="flex flex-col gap-3 sm:flex-row">
          <select value={table} onChange={(e) => setTable(e.target.value)} className="rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2">
            {data.allowedTables.map((name) => <option key={name}>{name}</option>)}
          </select>
          <Button disabled={run.isPending} onClick={() => { if (window.confirm(`Запустить VACUUM ANALYZE для ${table}? Операция может временно конкурировать за ресурсы базы.`)) run.mutate(); }}>{run.isPending ? 'Выполнение…' : 'Запустить VACUUM ANALYZE'}</Button>
        </div>
        {run.isError && <p role="alert" className="mt-2 text-sm text-danger">{run.error.message}</p>}
      </Card>

      <Card title="Журнал выполнения">
          <div className="space-y-2">
            {data.jobs.map((j) => (
              <div key={j.id} className="flex items-center gap-3 p-3 rounded-lg bg-asphalt">
                <Badge status={j.status === 'SUCCESS' ? 'APPROVED' : j.status === 'RUNNING' ? 'IN_REVIEW' : 'REJECTED'}>{j.status}</Badge>
                <div className="flex-1">
                  <div className="font-mono text-sm">{j.jobName}</div>
                  {j.message && <div className="text-xs text-muted">{j.message}</div>}
                </div>
                <span className="text-xs text-muted tabular-nums">
                  {new Date(j.startedAt).toLocaleString('ru-RU')}
                </span>
              </div>
            ))}
            {!data.jobs.length && <p className="text-sm text-muted">Операций пока нет.</p>}
          </div>
      </Card>

      <Card title="Схема, миграции и партиции">
        {schema.isLoading && <QueryLoader />}
        {schema.isError && <QueryError />}
        {schema.data && (
          <div className="grid gap-4 lg:grid-cols-2">
            <div>
              <h3 className="mb-2 font-medium">История миграций</h3>
              {!schema.data.migrations.length && <p className="text-sm text-muted">Записей пока нет.</p>}
              <ul className="space-y-2">
                {schema.data.migrations.map((migration) => (
                  <li key={`${migration.name}-${migration.startedAt}`} className="break-all rounded-lg bg-asphalt p-2 text-sm">
                    <code>{migration.name}</code>
                    <span className="ml-2 text-muted">{migration.rolledBackAt ? 'Откачена' : migration.finishedAt ? 'Применена' : 'Начата'}</span>
                  </li>
                ))}
              </ul>
            </div>
            <div>
              <h3 className="mb-2 font-medium">Партиции</h3>
              {!schema.data.partitions.length && <p className="text-sm text-muted">В текущей схеме партиций нет.</p>}
              <ul className="space-y-2">
                {schema.data.partitions.map((partition) => (
                  <li key={partition.partitionTable} className="break-all rounded-lg bg-asphalt p-2 text-sm">
                    <code>{partition.parentTable} → {partition.partitionTable}</code>
                    <p className="text-muted">{partition.partitionBound}</p>
                  </li>
                ))}
              </ul>
            </div>
          </div>
        )}
      </Card>
    </div>
  );
}
