import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useMutation, useQuery } from '@tanstack/react-query';
import { api } from '../shared/api/client';
import { Card } from '../shared/ui/Card';
import { PageHeader } from '../shared/ui/PageHeader';
import { Button } from '../shared/ui/Button';

interface ImportPreview { id: string; status: string; totalRows: number; validRows: number; errorCount: number; errors: { rowNumber: number; error: string }[] }
interface ImportJob extends ImportPreview { processedRows: number; createdAt: string; startedAt: string | null; finishedAt: string | null }

export function ImportApplicationsPage() {
  const [csv, setCsv] = useState('stage_id,driver_license,car_vin,car_number\n');
  const [jobId, setJobId] = useState('');
  const preview = useMutation({ mutationFn: () => api<ImportPreview>('/imports/preview', { method: 'POST', body: JSON.stringify({ csv }) }), onSuccess: (data) => setJobId(data.id) });
  const job = useQuery({
    queryKey: ['import-job', jobId], enabled: Boolean(jobId), queryFn: () => api<ImportJob>(`/imports/${jobId}`),
    refetchInterval: (query) => ['QUEUED', 'RUNNING'].includes(query.state.data?.status ?? '') ? 1000 : false,
  });
  const apply = useMutation({ mutationFn: () => api(`/imports/${jobId}/apply`, { method: 'POST' }), onSuccess: () => job.refetch() });

  return <div className="space-y-6">
    <PageHeader title="Импорт заявок из CSV" subtitle="Предпросмотр, построчная проверка и применение одним транзакционным заданием" action={<Link className="text-brand hover:underline" to="/applications">← Реестр заявок</Link>} />
    <Card title="Формат файла">
      <p className="text-sm text-muted">Заголовок должен быть: stage_id, driver_license, car_vin, car_number. В БД попадают только проверенные ссылки на этап, пилота и автомобиль; исходная лицензия и VIN не сохраняются в журнал импорта.</p>
      <input className="mt-4 block w-full text-sm" type="file" accept=".csv,text/csv" onChange={async (e) => {
        const file = e.target.files?.[0]; if (!file) return;
        if (file.size > 10_000_000) { preview.reset(); return; }
        setCsv(await file.text()); setJobId(''); preview.reset();
      }} />
      <textarea aria-label="CSV содержимое" value={csv} onChange={(e) => { setCsv(e.target.value); setJobId(''); }} spellCheck={false} className="mt-4 min-h-64 w-full rounded-xl border border-[var(--border)] bg-asphalt p-3 font-mono text-sm" />
      <div className="mt-3 flex flex-wrap gap-3">
        <Button disabled={preview.isPending || !csv.trim()} onClick={() => preview.mutate()}>{preview.isPending ? 'Проверка…' : 'Проверить и показать предпросмотр'}</Button>
        {preview.isError && <p role="alert" className="self-center text-sm text-danger">{preview.error.message}</p>}
      </div>
    </Card>
    {preview.data && <Card title="Предпросмотр">
      <div className="flex flex-wrap gap-x-6 gap-y-2 text-sm">
        <span>Строк: <strong>{preview.data.totalRows}</strong></span>
        <span>Готово к импорту: <strong>{preview.data.validRows}</strong></span>
        <span className={preview.data.errorCount ? 'text-danger' : 'text-success'}>Ошибок: <strong>{preview.data.errorCount}</strong></span>
        <span>Статус: <strong>{preview.data.status}</strong></span>
      </div>
      {preview.data.errors.length > 0 && <div className="mt-4 max-h-64 overflow-auto rounded-lg bg-asphalt p-3 text-sm">{preview.data.errors.map((error) => <p key={error.rowNumber}>Строка {error.rowNumber}: {error.error}</p>)}</div>}
      <Button className="mt-4" disabled={preview.data.status !== 'READY' || apply.isPending} onClick={() => { if (window.confirm(`Применить ${preview.data!.validRows} заявок одной транзакцией?`)) apply.mutate(); }}>{apply.isPending ? 'Постановка в очередь…' : 'Применить импорт'}</Button>
      {apply.isError && <p role="alert" className="mt-2 text-sm text-danger">{apply.error.message}</p>}
    </Card>}
    {job.data && <Card title="Состояние задания">
      <p>Статус: <strong>{job.data.status}</strong> · обработано {job.data.processedRows} из {job.data.totalRows} · ошибок {job.data.errorCount}</p>
      <div className="mt-3 h-2 overflow-hidden rounded bg-asphalt"><div className="h-full bg-brand transition-all" style={{ width: `${job.data.totalRows ? Math.min(100, Math.round(job.data.processedRows / job.data.totalRows * 100)) : 0}%` }} /></div>
      {job.data.status === 'COMPLETED' && <p className="mt-3 text-success">Заявки применены атомарно. Подробность записана в аудит.</p>}
      {job.data.status === 'FAILED' && <p className="mt-3 text-danger">Транзакция откатилась: новые заявки не добавлены. Обновите предпросмотр и исправьте CSV.</p>}
      {job.data.errors.length > 0 && <div className="mt-3 text-sm">{job.data.errors.map((error) => <p key={error.rowNumber}>Строка {error.rowNumber}: {error.error}</p>)}</div>}
    </Card>}
  </div>;
}
