import { useEffect, useState } from 'react';
import { keepPreviousData, useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Ban, CheckCircle2, Search, Ticket, Undo2 } from 'lucide-react';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { QueryError, QueryLoader } from '../shared/ui/QueryState';
import { Badge } from '../shared/ui/Badge';
import type { TicketView } from './PublicPage';

interface TicketsData {
  capacity: number;
  stages: { id: string; name: string; eventDate: string; reserved: number; issued: number; cancelled: number }[];
  items: (TicketView & { id: string })[];
}

type NextStatus = 'ISSUED' | 'CANCELLED' | 'RETURNED';
const TYPE_LABELS: Record<string, string> = { STANDARD: 'Трибуна', PADDOCK: 'Паддок' };
const CONFIRM: Record<NextStatus, string | null> = {
  ISSUED: null,
  CANCELLED: 'Отменить бронь? Места вернутся в продажу.',
  RETURNED: 'Оформить возврат оплаченного билета? Деньги выдаются в кассе, места вернутся в продажу.',
};

export function TicketsPage() {
  const client = useQueryClient();
  const [stageId, setStageId] = useState('');
  const [status, setStatus] = useState('RESERVED');
  const [search, setSearch] = useState('');
  const [q, setQ] = useState('');
  useEffect(() => { const id = setTimeout(() => setQ(search.trim()), 300); return () => clearTimeout(id); }, [search]);

  const params = new URLSearchParams({ ...(stageId ? { stageId } : {}), ...(status ? { status } : {}), ...(q ? { q } : {}) });
  const query = useQuery({ queryKey: ['tickets', stageId, status, q], queryFn: () => api<TicketsData>(`/tickets?${params}`), placeholderData: keepPreviousData });
  const change = useMutation({
    mutationFn: ({ id, next }: { id: string; next: NextStatus }) => api(`/tickets/${id}`, { method: 'PATCH', body: JSON.stringify({ status: next }) }),
    onSuccess: () => client.invalidateQueries({ queryKey: ['tickets'] }),
  });
  const act = (id: string, next: NextStatus) => { if (!CONFIRM[next] || window.confirm(CONFIRM[next]!)) change.mutate({ id, next }); };

  if (query.isLoading) return <QueryLoader />;
  if (query.isError || !query.data) return <QueryError message="Не удалось загрузить брони билетов." />;
  const { capacity, stages, items } = query.data;

  return <div className="space-y-6">
    <PageHeader title="Билеты (касса)" subtitle="Брони зрителей с публичного сайта: найдите бронь, примите оплату, выдайте или верните билет" />

    <div className="grid gap-4 md:grid-cols-2">
      {stages.map((s) => {
        const sold = s.reserved + s.issued;
        return <button key={s.id} type="button" onClick={() => setStageId(stageId === s.id ? '' : s.id)}
          className={`glass-card p-5 text-left ${stageId === s.id ? 'ring-2 ring-brand' : ''}`}>
          <p className="flex items-center gap-2 font-medium"><Ticket size={16} className="text-brand" /> {s.name}</p>
          <p className="text-xs text-muted">{new Date(s.eventDate).toLocaleDateString('ru-RU', { timeZone: 'UTC' })}</p>
          <div className="mt-3 h-2 overflow-hidden rounded-full bg-asphalt">
            <div className="flex h-full"><div className="bg-success" style={{ width: `${(s.issued / capacity) * 100}%` }} /><div className="bg-warning" style={{ width: `${(s.reserved / capacity) * 100}%` }} /></div>
          </div>
          <p className="mt-2 text-xs text-muted">Выдано {s.issued} · ждут оплаты {s.reserved} · отменено и возвращено {s.cancelled} · <b className="text-ink">свободно {Math.max(0, capacity - sold)}</b> из {capacity}</p>
        </button>;
      })}
    </div>

    <div className="flex flex-col gap-3 sm:flex-row">
      <div className="relative flex-1">
        <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-muted" />
        <input className="input-field pl-9" placeholder="Код DC-…, номер телефона (полностью или часть) или имя" value={search} onChange={(e) => setSearch(e.target.value)} aria-label="Поиск брони" />
      </div>
      <select className="input-field sm:w-56" value={status} onChange={(e) => setStatus(e.target.value)} aria-label="Статус брони">
        <option value="">Все статусы</option>
        <option value="RESERVED">Ждут оплаты</option>
        <option value="ISSUED">Выданы</option>
        <option value="CANCELLED">Отменены</option>
        <option value="RETURNED">Возвращены</option>
      </select>
    </div>

    {change.isError && <p role="alert" className="text-sm text-danger">{(change.error as Error).message}</p>}
    <div className="glass-card overflow-hidden">
      <table className="w-full text-sm">
        <thead><tr className="text-left text-muted"><th className="p-3">Код</th><th className="p-3">Зритель</th><th className="p-3">Телефон</th><th className="p-3">Этап</th><th className="p-3">Билеты</th><th className="p-3 text-right">Сумма</th><th className="p-3">Статус</th><th className="p-3" /></tr></thead>
        <tbody>
          {items.map((t) => <tr key={t.id} className="border-t border-[var(--border)]">
            <td className="p-3 whitespace-nowrap font-mono font-bold">{t.code}</td>
            <td className="p-3">{t.fullName}</td>
            <td className="p-3 whitespace-nowrap text-muted">{t.phone}</td>
            <td className="p-3">{t.stage.name}</td>
            <td className="p-3 whitespace-nowrap">{t.quantity} × {TYPE_LABELS[t.ticketType] ?? t.ticketType}</td>
            <td className="p-3 text-right tabular-nums whitespace-nowrap">{t.price.toLocaleString('ru-RU')} ₽</td>
            <td className="p-3"><Badge status={t.status} /></td>
            <td className="p-3">
              <div className="flex gap-2">
                {t.status === 'RESERVED' && <>
                  <button type="button" disabled={change.isPending} onClick={() => act(t.id, 'ISSUED')}
                    className="inline-flex items-center gap-1 whitespace-nowrap rounded-lg bg-success/15 px-3 py-1.5 text-xs font-medium text-success hover:bg-success/25"><CheckCircle2 size={14} /> Оплачен, выдан</button>
                  <button type="button" disabled={change.isPending} onClick={() => act(t.id, 'CANCELLED')}
                    className="inline-flex items-center gap-1 whitespace-nowrap rounded-lg bg-danger/10 px-3 py-1.5 text-xs font-medium text-danger hover:bg-danger/20"><Ban size={14} /> Отменить</button>
                </>}
                {t.status === 'ISSUED' && <button type="button" disabled={change.isPending} onClick={() => act(t.id, 'RETURNED')}
                  className="inline-flex items-center gap-1 whitespace-nowrap rounded-lg bg-warning/15 px-3 py-1.5 text-xs font-medium text-warning hover:bg-warning/25"><Undo2 size={14} /> Возврат</button>}
              </div>
            </td>
          </tr>)}
          {!items.length && <tr><td colSpan={8} className="p-6 text-center text-muted">Броней не найдено</td></tr>}
        </tbody>
      </table>
    </div>
  </div>;
}
