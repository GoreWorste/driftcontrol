import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Badge } from '../../shared/ui/Badge';
import { Button } from '../../shared/ui/Button';

export function DbaMaintenancePage() {
  const qc = useQueryClient();
  const [table, setTable] = useState('applications');
  const { data, isLoading } = useQuery({
    queryKey: ['dba-maintenance'],
    queryFn: () => api<{ jobs: { id: string; jobName: string; status: string; message?: string; startedAt: string; finishedAt?: string }[]; scheduler: { extension: string; configured: boolean; jobs: { jobid: number; schedule: string; command: string; active: boolean }[] } }>('/dba/maintenance'),
  });
  const run = useMutation({
    mutationFn: () => api('/dba/maintenance', { method: 'POST', body: JSON.stringify({ operation: 'VACUUM_ANALYZE', table }) }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['dba-maintenance'] }),
  });

  return (
    <div className="space-y-6">
      <h2 className="font-display text-2xl font-bold">Обслуживание</h2>

      <Card title="Планировщик обслуживания">
        <p className="text-sm text-muted">Расписание берётся из установленного расширения PostgreSQL.</p>
        {data?.scheduler.configured ? <div className="mt-3 space-y-2">{data.scheduler.jobs.length ? data.scheduler.jobs.map((j) => <div key={j.jobid} className="rounded-lg bg-asphalt p-3 text-sm"><span className="font-mono">#{j.jobid}</span> · {j.schedule} · {j.active ? 'активно' : 'выключено'}<pre className="mt-1 overflow-x-auto text-xs text-muted">{j.command}</pre></div>) : <p className="mt-3 text-sm">pg_cron установлен, заданий нет.</p>}</div> : <p className="mt-3 rounded-lg bg-asphalt p-3 text-sm">pg_cron не установлен. Автоматическое расписание на этом стенде не настроено.</p>}
      </Card>

      <Card title="Ручное обслуживание">
        <p className="text-sm text-muted mb-3">Запускается только заранее определённая VACUUM ANALYZE по выбранной таблице. Произвольный SQL из интерфейса не выполняется.</p>
        <div className="flex flex-col gap-3 sm:flex-row">
          <select value={table} onChange={(e) => setTable(e.target.value)} className="rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2">
            {['applications', 'stages', 'audit_log', 'users', 'stage_results', 'championship_standings'].map((name) => <option key={name}>{name}</option>)}
          </select>
          <Button disabled={run.isPending} onClick={() => { if (window.confirm(`Запустить VACUUM ANALYZE для ${table}? Операция может временно конкурировать за ресурсы базы.`)) run.mutate(); }}>{run.isPending ? 'Выполнение…' : 'Запустить VACUUM ANALYZE'}</Button>
        </div>
        {run.isError && <p role="alert" className="mt-2 text-sm text-danger">{run.error.message}</p>}
      </Card>

      <Card title="Журнал выполнения">
        {isLoading ? <div>Загрузка...</div> : (
          <div className="space-y-2">
            {data?.jobs.map((j) => (
              <div key={j.id} className="flex items-center gap-3 p-3 rounded-lg bg-asphalt">
                <Badge status={j.status === 'SUCCESS' ? 'APPROVED' : 'REJECTED'}>{j.status}</Badge>
                <div className="flex-1">
                  <div className="font-mono text-sm">{j.jobName}</div>
                  {j.message && <div className="text-xs text-muted">{j.message}</div>}
                </div>
                <span className="text-xs text-muted tabular-nums">
                  {new Date(j.startedAt).toLocaleString('ru-RU')}
                </span>
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
}
