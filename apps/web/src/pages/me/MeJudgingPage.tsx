import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Gavel } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { Badge } from '../../shared/ui/Badge';

interface Assignment {
  stage: { id: string; name: string; status: string; championship: string; track: string };
  applications: { id: string; carNumber: number; driver: string; car: string; score: number | null; reason: string | null }[];
}

function ScoreRow({ stageId, application }: { stageId: string; application: Assignment['applications'][number] }) {
  const qc = useQueryClient();
  const [score, setScore] = useState(application.score === null ? '' : String(application.score));
  const [reason, setReason] = useState(application.reason ?? '');
  const mutation = useMutation({
    mutationFn: () => api(`/judging/stages/${stageId}/scores`, {
      method: 'POST', body: JSON.stringify({ applicationId: application.id, score: Number(score), reason: reason || undefined }),
    }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['judge-assignments'] }),
  });
  return <div className="grid gap-3 border-t border-[var(--border)] py-4 md:grid-cols-[1fr_160px_1fr_auto] md:items-end">
    <div><p className="font-medium">№ {application.carNumber} · {application.driver}</p><p className="text-sm text-muted">{application.car}</p></div>
    <label className="text-sm text-muted">Оценка (0–100)
      <input aria-label={`Оценка пилота ${application.driver}`} type="number" min="0" max="100" step="0.01" value={score} onChange={(e) => setScore(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2 text-ink" />
    </label>
    <label className="text-sm text-muted">Комментарий / причина изменения
      <input value={reason} maxLength={500} onChange={(e) => setReason(e.target.value)} className="mt-1 w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2 text-ink" />
    </label>
    <Button disabled={mutation.isPending || score === '' || !Number.isFinite(Number(score)) || Number(score) < 0 || Number(score) > 100} onClick={() => mutation.mutate()}>{mutation.isPending ? 'Сохранение…' : application.score === null ? 'Сохранить' : 'Обновить'}</Button>
    {mutation.isError && <p role="alert" className="text-sm text-danger md:col-span-4">{mutation.error.message}</p>}
  </div>;
}

export function MeJudgingPage() {
  const { data, isLoading, isError } = useQuery({
    queryKey: ['judge-assignments'],
    queryFn: () => api<Assignment[]>('/judging/assignments'),
  });
  return <div className="space-y-6">
    <div><h2 className="font-display text-2xl font-bold flex items-center gap-2"><Gavel className="text-brand" /> Судейская панель</h2><p className="text-muted mt-1">Оценки сохраняются в базе данных; каждое изменение попадает в журнал аудита.</p></div>
    {isLoading && <p>Загрузка назначений…</p>}
    {isError && <p role="alert" className="text-danger">Не удалось загрузить назначения судьи.</p>}
    {!isLoading && !isError && data?.length === 0 && <Card><p className="text-muted">У вас пока нет назначенных этапов. Организатор должен назначить судью на этап.</p></Card>}
    {data?.map(({ stage, applications }) => <Card key={stage.id} title={stage.name} action={<Badge status={stage.status === 'IN_PROGRESS' ? 'IN_REVIEW' : 'DRAFT'}>{stage.status}</Badge>}>
      <p className="text-sm text-muted mb-3">{stage.championship} · {stage.track} · допущено пилотов: {applications.length}</p>
      {stage.status !== 'IN_PROGRESS' && <p className="mb-3 text-sm text-warning">Этап закрыт. Судья может просматривать свои оценки, но изменение требует главного организатора.</p>}
      {applications.length === 0 ? <p className="text-muted">На этапе пока нет допущенных заявок.</p> : applications.map((app) => <ScoreRow key={app.id} stageId={stage.id} application={app} />)}
    </Card>)}
  </div>;
}
