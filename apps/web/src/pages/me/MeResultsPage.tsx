import { useQuery } from '@tanstack/react-query';
import { Trophy } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';

export function MeResultsPage() {
  const { data, isLoading } = useQuery({
    queryKey: ['me-results'],
    queryFn: () => api<{
      stageResults: { id: string; stage: string; championship: string; track: string; carNumber: number; qualificationTotal: number | null; finalPlace: number | null; pointsAwarded: number | null }[];
      standings: { championship: string; totalPoints: number; stagesCounted: number; position: number | null }[];
    }>('/me/results'),
  });

  if (isLoading) return <div className="text-muted">Загрузка...</div>;

  return (
    <div className="space-y-6">
      {data?.standings.length ? (
        <div>
          <h3 className="font-display text-lg font-semibold mb-3 flex items-center gap-2">
            <Trophy size={20} className="text-brand" /> Чемпионат
          </h3>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {data.standings.map((s) => (
              <Card key={s.championship}>
                <h4 className="font-medium">{s.championship}</h4>
                <div className="mt-2 flex gap-6 text-sm">
                  <div><span className="text-muted">Место:</span> <strong>{s.position ?? '—'}</strong></div>
                  <div><span className="text-muted">Очки:</span> <strong>{s.totalPoints}</strong></div>
                  <div><span className="text-muted">Этапов:</span> <strong>{s.stagesCounted}</strong></div>
                </div>
              </Card>
            ))}
          </div>
        </div>
      ) : null}

      <div>
        <h3 className="font-display text-lg font-semibold mb-3">Результаты этапов</h3>
        {!data?.stageResults.length ? (
          <Card><p className="text-muted">Результатов пока нет</p></Card>
        ) : (
          <div className="bg-surface rounded-xl border border-[var(--border)] overflow-hidden">
            <table className="w-full text-sm">
              <thead className="bg-asphalt">
                <tr>
                  <th className="text-left p-3 font-medium">Этап</th>
                  <th className="text-left p-3 font-medium hidden md:table-cell">Чемпионат</th>
                  <th className="text-left p-3 font-medium">Место</th>
                  <th className="text-left p-3 font-medium hidden sm:table-cell">Квалиф.</th>
                  <th className="text-left p-3 font-medium">Очки</th>
                </tr>
              </thead>
              <tbody>
                {data.stageResults.map((r) => (
                  <tr key={r.id} className="border-t border-[var(--border)]">
                    <td className="p-3">{r.stage}<span className="text-muted text-xs block">№{r.carNumber}</span></td>
                    <td className="p-3 hidden md:table-cell text-muted">{r.championship}</td>
                    <td className="p-3 font-medium tabular-nums">{r.finalPlace ?? '—'}</td>
                    <td className="p-3 hidden sm:table-cell tabular-nums">{r.qualificationTotal?.toFixed(1) ?? '—'}</td>
                    <td className="p-3 tabular-nums">{r.pointsAwarded ?? '—'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
