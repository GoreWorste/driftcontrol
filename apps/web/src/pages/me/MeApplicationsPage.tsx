import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Badge } from '../../shared/ui/Badge';
import { ApplicationForm } from '../../shared/ui/ApplicationForm';
import { useAuth } from '../../shared/auth/AuthContext';
export function MeApplicationsPage() {
  const { hasRole } = useAuth();
  const [page, setPage] = useState(1);

  const { data, isLoading } = useQuery({
    queryKey: ['me-applications', page],
    queryFn: () => api<{
      items: { id: string; carNumber: number; driver: string; car: string; status: string; statusName: string; stage: string; championship: string; submittedAt: string | null; isOwn: boolean }[];
      total: number; size: number; scope: string;
    }>(`/me/applications?page=${page}&size=25`),
  });

  const totalPages = data ? Math.ceil(data.total / data.size) : 1;

  if (isLoading) return <div className="text-muted">Загрузка...</div>;

  return (
    <div className="space-y-4">
      {hasRole('DRIVER') && <ApplicationForm />}
      <p className="text-sm text-muted">
        {data?.scope === 'own' ? 'Заявки, поданные от вашего имени' : 'Все заявки в системе'}
      </p>

      <div className="bg-surface rounded-xl border border-[var(--border)] overflow-hidden">
        <table className="w-full text-sm">
          <thead className="bg-asphalt">
            <tr>
              <th className="text-left p-3 font-medium">№</th>
              <th className="text-left p-3 font-medium">Пилот</th>
              <th className="text-left p-3 font-medium hidden md:table-cell">Авто</th>
              <th className="text-left p-3 font-medium hidden lg:table-cell">Этап</th>
              <th className="text-left p-3 font-medium">Статус</th>
            </tr>
          </thead>
          <tbody>
            {data?.items.map((a) => (
              <tr key={a.id} className="border-t border-[var(--border)] hover:bg-asphalt/50">
                <td className="p-3 tabular-nums font-medium">{a.carNumber}</td>
                <td className="p-3">{a.driver}</td>
                <td className="p-3 hidden md:table-cell text-muted">{a.car}</td>
                <td className="p-3 hidden lg:table-cell text-muted">{a.stage}</td>
                <td className="p-3"><Badge status={a.status}>{a.statusName}</Badge></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {totalPages > 1 && (
        <div className="flex gap-2 justify-center">
          <button disabled={page <= 1} onClick={() => setPage(page - 1)} className="px-3 py-1 rounded border border-[var(--border)] text-sm disabled:opacity-50">←</button>
          <span className="text-sm text-muted py-1">{page} / {totalPages}</span>
          <button disabled={page >= totalPages} onClick={() => setPage(page + 1)} className="px-3 py-1 rounded border border-[var(--border)] text-sm disabled:opacity-50">→</button>
        </div>
      )}
    </div>
  );
}
