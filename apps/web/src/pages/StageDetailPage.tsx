import { useState } from 'react';
import { useParams } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api } from '../shared/api/client';
import { useAuth } from '../shared/auth/AuthContext';
import { Card } from '../shared/ui/Card';
import { Button } from '../shared/ui/Button';
import { Badge } from '../shared/ui/Badge';
import { QueryLoader, QueryError } from '../shared/ui/QueryState';
import { ChartCard } from '../shared/charts/ChartCard';
import { PieChartWidget } from '../shared/charts/PieChartWidget';
import { BarChartWidget } from '../shared/charts/BarChartWidget';
import { toChartData } from '../shared/charts/chartTheme';

export function StageDetailPage() {
  const { id } = useParams();
  const { hasPermission } = useAuth();
  const queryClient = useQueryClient();
  const canAssign = hasPermission('judge.assign');
  const canCorrectResults = hasPermission('score.edit_after_close');
  const [judgeUserId, setJudgeUserId] = useState('');
  const [correction, setCorrection] = useState({ applicationId: '', score: '', reason: '' });
  const { data, isLoading, isError } = useQuery({
    queryKey: ['stage', id],
    queryFn: () => api<{
      name: string; status: string; funnel: Record<string, number>;
      applications: { id: string; carNumber: number; driver: string; car: string; status: string; statusName: string }[];
      results: { applicationId: string; place: number; driver: string; qualificationTotal: number; points: number }[];
    }>(`/stages/${id}`),
    enabled: !!id,
  });
  const assignments = useQuery({ queryKey: ['stage-judges', id], queryFn: () => api<{ id: string; name: string; assignedAt: string }[]>(`/stages/${id}/judges`), enabled: !!id && canAssign });
  const references = useQuery({ queryKey: ['stage-references'], queryFn: () => api<{ judges: { id: string; name: string }[] }>('/stages/references'), enabled: canAssign });
  const assignJudge = useMutation({
    mutationFn: () => api(`/stages/${id}/judges`, { method: 'POST', body: JSON.stringify({ judgeUserId }) }),
    onSuccess: async () => { setJudgeUserId(''); await queryClient.invalidateQueries({ queryKey: ['stage-judges', id] }); },
  });
  const correctResult = useMutation({
    mutationFn: () => api(`/judging/stages/${id}/scores`, {
      method: 'POST',
      body: JSON.stringify({ ...correction, score: Number(correction.score), reason: correction.reason.trim() }),
    }),
    onSuccess: async () => {
      setCorrection({ applicationId: '', score: '', reason: '' });
      await Promise.all([['stage', id], ['stages'], ['public-results'], ['dashboard-stats']].map((queryKey) =>
        queryClient.invalidateQueries({ queryKey })));
    },
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError message="Этап не найден" />;

  const funnelData = toChartData(data.funnel);
  const resultsData = data.results?.map((r) => ({
    name: r.driver.split(' ')[0],
    value: r.points,
    qualification: r.qualificationTotal,
  })) ?? [];

  return (
    <div className="space-y-6">
      <div className="flex items-center gap-3">
        <h2 className="font-display text-2xl font-bold">{data.name}</h2>
        <Badge status={data.status}>{data.status}</Badge>
      </div>

      {canAssign && <Card title="Назначение судей" hover={false}>
        <div className="flex flex-col gap-3 sm:flex-row">
          <select aria-label="Выберите судью" className="min-w-0 flex-1 rounded-xl border border-[var(--border)] bg-asphalt px-3 py-2 text-sm" value={judgeUserId} onChange={(event) => setJudgeUserId(event.target.value)}>
            <option value="">Выберите пользователя с ролью «Судья»</option>
            {references.data?.judges.map((judge) => <option key={judge.id} value={judge.id}>{judge.name}</option>)}
          </select>
          <Button size="sm" disabled={!judgeUserId || assignJudge.isPending} onClick={() => assignJudge.mutate()}>{assignJudge.isPending ? 'Назначаем…' : 'Назначить'}</Button>
        </div>
        {assignJudge.isError && <p role="alert" className="mt-2 text-sm text-danger">{assignJudge.error.message}</p>}
        <div className="mt-4 space-y-2 text-sm">
          {assignments.data?.map((judge) => <div key={judge.id} className="flex justify-between rounded-lg bg-asphalt px-3 py-2"><span>{judge.name}</span><span className="text-muted">назначен {new Date(judge.assignedAt).toLocaleDateString('ru-RU')}</span></div>)}
          {assignments.isError && <p className="text-muted">Список назначений недоступен.</p>}
          {assignments.data?.length === 0 && <p className="text-muted">Судьи ещё не назначены.</p>}
        </div>
      </Card>}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {funnelData.length > 0 && (
          <ChartCard title="Воронка заявок">
            <PieChartWidget data={funnelData} />
          </ChartCard>
        )}
        {resultsData.length > 0 && (
          <ChartCard title="Очки участников">
            <BarChartWidget data={resultsData} color="#E2A03F" />
          </ChartCard>
        )}
      </div>

      {data.results?.length > 0 && (
        <Card title="Результаты" hover={false}>
          <table className="w-full text-sm">
            <thead>
              <tr className="text-muted">
                <th className="text-left p-2">Место</th>
                <th className="text-left p-2">Пилот</th>
                <th className="text-right p-2">Баллы</th>
                <th className="text-right p-2">Очки</th>
              </tr>
            </thead>
            <tbody>
              {data.results.map((r) => (
                <tr key={r.applicationId} className="border-t border-[var(--border)] table-row-hover">
                  <td className="p-2 tabular-nums font-medium">{r.place}</td>
                  <td className="p-2">{r.driver}</td>
                  <td className="p-2 text-right tabular-nums">{r.qualificationTotal?.toFixed(1)}</td>
                  <td className="p-2 text-right tabular-nums">{r.points}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      )}

      {canCorrectResults && ['COMPLETED', 'PUBLISHED'].includes(data.status) && data.results.length > 0 && (
        <Card title="Корректировка результатов" hover={false}>
          <form className="grid gap-3 sm:grid-cols-2" onSubmit={(event) => { event.preventDefault(); correctResult.mutate(); }}>
            <label className="text-sm">Пилот
              <select required className="mt-1 block w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" value={correction.applicationId} onChange={(event) => setCorrection({ ...correction, applicationId: event.target.value })}>
                <option value="">Выберите пилота</option>
                {data.results.map((result) => <option key={result.applicationId} value={result.applicationId}>{result.driver}</option>)}
              </select>
            </label>
            <label className="text-sm">Баллы
              <input required type="number" min={0} max={100} step="0.01" className="mt-1 block w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" value={correction.score} onChange={(event) => setCorrection({ ...correction, score: event.target.value })} />
            </label>
            <label className="text-sm sm:col-span-2">Причина
              <textarea required maxLength={500} className="mt-1 block w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" value={correction.reason} onChange={(event) => setCorrection({ ...correction, reason: event.target.value })} />
            </label>
            {data.status === 'PUBLISHED' && <p className="text-sm text-muted sm:col-span-2">После корректировки итоговый протокол потребуется опубликовать заново.</p>}
            {correctResult.error && <p role="alert" className="text-sm text-danger sm:col-span-2">{correctResult.error.message}</p>}
            {correctResult.isSuccess && <p role="status" className="text-sm text-muted sm:col-span-2">Результаты пересчитаны.</p>}
            <Button type="submit" disabled={!correction.applicationId || !correction.score || !correction.reason.trim() || correctResult.isPending}>Сохранить корректировку</Button>
          </form>
        </Card>
      )}

      <Card title={`Заявки (${data.applications?.length ?? 0})`} hover={false}>
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-muted">
                <th className="text-left p-2">№</th>
                <th className="text-left p-2">Пилот</th>
                <th className="text-left p-2 hidden sm:table-cell">Авто</th>
                <th className="text-left p-2">Статус</th>
              </tr>
            </thead>
            <tbody>
              {data.applications?.map((a) => (
                <tr key={a.id} className="border-t border-[var(--border)] table-row-hover">
                  <td className="p-2 tabular-nums">{a.carNumber}</td>
                  <td className="p-2">{a.driver}</td>
                  <td className="p-2 hidden sm:table-cell text-muted">{a.car}</td>
                  <td className="p-2"><Badge status={a.status}>{a.statusName}</Badge></td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Card>
    </div>
  );
}
