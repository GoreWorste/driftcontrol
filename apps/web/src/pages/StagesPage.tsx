import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { useState } from 'react';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { Badge } from '../shared/ui/Badge';
import { useAuth } from '../shared/auth/AuthContext';

interface Stage {
  id: string;
  stageNo: number;
  name: string;
  status: string;
  eventDate: string;
  schedulePublishedAt: string | null;
  participantsLimit: number;
  applicationsCount: number;
  championship: { name: string };
  track: { name: string; city: string };
}

interface References {
  championships: { id: string; name: string }[];
  tracks: { id: string; name: string; city: string }[];
}

function localInputDate(date: Date) {
  const local = new Date(date.getTime() - date.getTimezoneOffset() * 60_000);
  return local.toISOString().slice(0, 16);
}

const primaryButtonClass = 'rounded-xl bg-brand px-4 py-2 text-sm font-semibold text-asphalt hover:brightness-110 disabled:opacity-50';

export function StagesPage() {
  const { hasPermission } = useAuth();
  const queryClient = useQueryClient();
  const canCreate = hasPermission('stage.create');
  const canUpdate = hasPermission('stage.update');
  const canClose = hasPermission('stage.close');
  const canPublishSchedule = hasPermission('stage.publish');
  const canPublishResults = hasPermission('result.publish');
  const [showCreate, setShowCreate] = useState(false);
  const [form, setForm] = useState(() => {
    const now = new Date();
    const addDays = (days: number) => new Date(now.getTime() + days * 86_400_000);
    return { championshipId: '', trackId: '', stageNo: 1, name: '', eventDate: localInputDate(addDays(3)), registrationOpensAt: localInputDate(now), registrationClosesAt: localInputDate(addDays(2)), participantsLimit: 40 };
  });
  const { data, isLoading } = useQuery({
    queryKey: ['stages'],
    queryFn: () => api<Stage[]>('/stages'),
  });
  const { data: references } = useQuery({
    queryKey: ['stage-references'],
    queryFn: () => api<References>('/stages/references'),
    enabled: canCreate,
  });
  const createStage = useMutation({
    mutationFn: () => api('/stages', { method: 'POST', body: JSON.stringify({ ...form, eventDate: new Date(form.eventDate).toISOString(), registrationOpensAt: new Date(form.registrationOpensAt).toISOString(), registrationClosesAt: new Date(form.registrationClosesAt).toISOString() }) }),
    onSuccess: async () => { await queryClient.invalidateQueries({ queryKey: ['stages'] }); await queryClient.invalidateQueries({ queryKey: ['stage-references'] }); setShowCreate(false); setForm((current) => ({ ...current, name: '' })); },
  });
  const changeStatus = useMutation({
    mutationFn: ({ id, status }: { id: string; status: string }) => api(`/stages/${id}/status`, { method: 'PATCH', body: JSON.stringify({ status }) }),
    onSuccess: async () => { await queryClient.invalidateQueries({ queryKey: ['stages'] }); await queryClient.invalidateQueries({ queryKey: ['stage'] }); await queryClient.invalidateQueries({ queryKey: ['championships'] }); await queryClient.invalidateQueries({ queryKey: ['public-results'] }); },
  });
  const publishSchedule = useMutation({
    mutationFn: ({ id, published }: { id: string; published: boolean }) => api(`/stages/${id}/schedule`, { method: 'PATCH', body: JSON.stringify({ published }) }),
    onSuccess: async () => {
      await Promise.all([['stages'], ['stage'], ['public-results']].map((queryKey) =>
        queryClient.invalidateQueries({ queryKey })));
    },
  });

  const nextStatus: Record<string, { status: string; label: string; permission: boolean }> = {
    DRAFT: { status: 'REGISTRATION_OPEN', label: 'Открыть регистрацию', permission: canUpdate },
    REGISTRATION_OPEN: { status: 'REGISTRATION_CLOSED', label: 'Закрыть регистрацию', permission: canUpdate },
    REGISTRATION_CLOSED: { status: 'IN_PROGRESS', label: 'Начать соревнование', permission: canUpdate },
    IN_PROGRESS: { status: 'COMPLETED', label: 'Завершить и рассчитать результаты', permission: canClose },
    COMPLETED: { status: 'PUBLISHED', label: 'Опубликовать результаты', permission: canPublishResults },
  };

  const inputClass = 'w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2 text-sm';

  if (isLoading) {
    return <div className="flex justify-center py-20"><div className="loader-ring" /></div>;
  }

  return (
    <div className="space-y-6">
      <PageHeader title="Этапы" subtitle="Календарь соревнований" action={canCreate ? <button className={primaryButtonClass} onClick={() => setShowCreate((value) => !value)}>{showCreate ? 'Скрыть форму' : 'Создать этап'}</button> : undefined} />

      {showCreate && (
        <form className="glass rounded-2xl p-5 grid gap-4 md:grid-cols-2" onSubmit={(event) => { event.preventDefault(); createStage.mutate(); }}>
          <label className="text-sm space-y-1">Чемпионат<select className={inputClass} required value={form.championshipId} onChange={(event) => setForm({ ...form, championshipId: event.target.value })}><option value="">Выберите чемпионат</option>{references?.championships.map((item) => <option key={item.id} value={item.id}>{item.name}</option>)}</select></label>
          <label className="text-sm space-y-1">Трасса<select className={inputClass} required value={form.trackId} onChange={(event) => setForm({ ...form, trackId: event.target.value })}><option value="">Выберите трассу</option>{references?.tracks.map((item) => <option key={item.id} value={item.id}>{item.name} — {item.city}</option>)}</select></label>
          <label className="text-sm space-y-1">Название<input className={inputClass} required minLength={3} maxLength={200} value={form.name} onChange={(event) => setForm({ ...form, name: event.target.value })} placeholder="Например, Весенний этап" /></label>
          <label className="text-sm space-y-1">Номер этапа<input className={inputClass} type="number" min={1} max={999} required value={form.stageNo} onChange={(event) => setForm({ ...form, stageNo: Number(event.target.value) })} /></label>
          <label className="text-sm space-y-1">Дата соревнования<input className={inputClass} type="datetime-local" required value={form.eventDate} onChange={(event) => setForm({ ...form, eventDate: event.target.value })} /></label>
          <label className="text-sm space-y-1">Лимит участников<input className={inputClass} type="number" min={1} max={5000} required value={form.participantsLimit} onChange={(event) => setForm({ ...form, participantsLimit: Number(event.target.value) })} /></label>
          <label className="text-sm space-y-1">Начало регистрации<input className={inputClass} type="datetime-local" required value={form.registrationOpensAt} onChange={(event) => setForm({ ...form, registrationOpensAt: event.target.value })} /></label>
          <label className="text-sm space-y-1">Окончание регистрации<input className={inputClass} type="datetime-local" required value={form.registrationClosesAt} onChange={(event) => setForm({ ...form, registrationClosesAt: event.target.value })} /></label>
          {createStage.error && <p className="md:col-span-2 text-sm text-danger">{createStage.error.message}</p>}
          <div className="md:col-span-2 flex justify-end"><button className={primaryButtonClass} disabled={createStage.isPending || !references?.championships.length || !references.tracks.length}>{createStage.isPending ? 'Сохраняем…' : 'Создать черновик этапа'}</button></div>
        </form>
      )}
      {changeStatus.error && <div role="alert" className="rounded-xl border border-danger/30 bg-danger/10 p-3 text-sm text-danger">{changeStatus.error.message}</div>}
      {publishSchedule.error && <div role="alert" className="rounded-xl border border-danger/30 bg-danger/10 p-3 text-sm text-danger">{publishSchedule.error.message}</div>}

      <div className="glass rounded-2xl overflow-hidden animate-fade-in-up">
        <table className="w-full text-sm">
          <thead className="bg-asphalt/80">
            <tr>
              <th className="text-left p-4 font-medium">Этап</th>
              <th className="text-left p-4 font-medium hidden md:table-cell">Трасса</th>
              <th className="text-left p-4 font-medium">Дата</th>
              <th className="text-left p-4 font-medium">Статус</th>
              <th className="text-right p-4 font-medium tabular-nums">Заявки</th>
              <th className="text-right p-4 font-medium">Действие</th>
            </tr>
          </thead>
          <tbody>
            {data?.map((s) => (
              <tr key={s.id} className="border-t border-[var(--border)] table-row-hover">
                <td className="p-4">
                  <Link to={`/stages/${s.id}`} className="font-medium hover:text-brand transition-colors duration-300">{s.name}</Link>
                  <div className="text-xs text-muted mt-0.5">{s.championship.name}</div>
                  {(s.schedulePublishedAt || s.status === 'PUBLISHED') && <div className="text-xs text-muted mt-0.5">Расписание опубликовано</div>}
                </td>
                <td className="p-4 hidden md:table-cell text-muted">{s.track.name}, {s.track.city}</td>
                <td className="p-4 tabular-nums">{new Date(s.eventDate).toLocaleDateString('ru-RU')}</td>
                <td className="p-4"><Badge status={s.status}>{s.status}</Badge></td>
                <td className="p-4 text-right tabular-nums font-medium">{s.applicationsCount}/{s.participantsLimit}</td>
                <td className="p-4">
                  <div className="flex flex-wrap justify-end gap-2">
                    {canPublishSchedule && s.status !== 'PUBLISHED' &&
                      <button className="text-xs rounded-lg border border-[var(--border)] px-3 py-2 hover:bg-brand/10 disabled:opacity-50" disabled={publishSchedule.isPending} onClick={() => publishSchedule.mutate({ id: s.id, published: !s.schedulePublishedAt })}>{s.schedulePublishedAt ? 'Снять расписание' : 'Опубликовать расписание'}</button>}
                    {nextStatus[s.status]?.permission &&
                      <button className="text-xs rounded-lg border border-brand/30 px-3 py-2 hover:bg-brand/10 disabled:opacity-50" disabled={changeStatus.isPending} onClick={() => changeStatus.mutate({ id: s.id, status: nextStatus[s.status].status })}>{nextStatus[s.status].label}</button>}
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
