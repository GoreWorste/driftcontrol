import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Download } from 'lucide-react';
import { api } from '../shared/api/client';
import { Card } from '../shared/ui/Card';
import { PageHeader } from '../shared/ui/PageHeader';
import { Button } from '../shared/ui/Button';
import { downloadCsv } from '../shared/utils/csv';
import { useAuth } from '../shared/auth/AuthContext';

interface AuditItem {
  id: string; createdAt: string; action: string; objectType: string; objectId: string | null;
  before: unknown; after: unknown; reason: string | null; ip: string | null; userAgent: string | null;
  actor: { login: string; fullName: string } | null;
  actorId?: string | null;
}

export function AuditPage() {
  const { hasPermission } = useAuth();
  const technical = hasPermission('dba.audit.read');
  const path = technical ? '/dba/audit' : '/audit';
  const [page, setPage] = useState(1);
  const { data, isLoading, isError } = useQuery({
    queryKey: ['audit', path, page], queryFn: () => api<{ items: AuditItem[]; total: number; page: number; size: number }>(`${path}?page=${page}&size=50`),
  });
  const exportPage = () => {
    const items = data?.items ?? [];
    downloadCsv(`driftcontrol-audit-page-${page}.csv`, ['Время UTC', 'Действие', 'Объект', 'ID объекта', 'Пользователь', 'Причина', 'До', 'После'], items.map((row) => [row.createdAt, row.action, row.objectType, row.objectId, row.actor?.login ?? row.actorId, row.reason, JSON.stringify(row.before), JSON.stringify(row.after)]));
  };
  return <div className="space-y-6">
    <PageHeader title={technical ? 'Технический аудит' : 'Журнал бизнес-аудита'} action={<Button variant="secondary" onClick={exportPage}><Download size={16} className="mr-2" /> CSV этой страницы</Button>} />
    {isLoading && <p>Загрузка журнала…</p>}
    {isError && <p role="alert" className="text-danger">Журнал недоступен.</p>}
    <Card>
      <div className="space-y-3">{data?.items.map((item) => <details key={item.id} className="rounded-lg bg-asphalt p-3">
        <summary className="flex cursor-pointer flex-wrap items-center gap-x-4 gap-y-1 text-sm"><time className="text-muted">{new Date(item.createdAt).toLocaleString('ru-RU')}</time><strong>{item.action}</strong><span>{item.objectType} #{item.objectId ?? '—'}</span><span className="text-muted">{item.actor?.login ?? item.actorId ?? 'Система'}</span></summary>
        {!technical && <div className="mt-3 grid gap-3 text-xs md:grid-cols-2"><pre className="overflow-auto rounded bg-surface p-3">До: {JSON.stringify(item.before, null, 2) ?? '—'}</pre><pre className="overflow-auto rounded bg-surface p-3">После: {JSON.stringify(item.after, null, 2) ?? '—'}</pre></div>}
        {item.reason && <p className="mt-2 text-sm text-muted">Причина: {item.reason}</p>}
      </details>)}</div>
      {!isLoading && data?.items.length === 0 && <p className="text-sm text-muted">Записей нет.</p>}
    </Card>
    {data && data.total > data.size && <div className="flex items-center justify-center gap-4"><Button variant="secondary" disabled={page <= 1} onClick={() => setPage(page - 1)}>Назад</Button><span className="text-sm text-muted">Страница {page} из {Math.ceil(data.total / data.size)}</span><Button variant="secondary" disabled={page >= Math.ceil(data.total / data.size)} onClick={() => setPage(page + 1)}>Вперёд</Button></div>}
  </div>;
}
