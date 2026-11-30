import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { Badge } from '../../shared/ui/Badge';

export function DbaBackupsPage() {
  const qc = useQueryClient();
  const { data, isLoading } = useQuery({
    queryKey: ['dba-backups'],
    queryFn: () => api<{ id: string; backupType: string; filePath: string; sizeBytes: string; status: string; createdAt: string; verifiedAt?: string }[]>('/dba/backups'),
  });

  const createBackup = useMutation({
    mutationFn: () => api('/dba/backups', { method: 'POST' }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['dba-backups'] }),
  });

  const formatSize = (bytes: string) => {
    const n = Number(bytes);
    return n > 1e6 ? `${(n / 1e6).toFixed(1)} MB` : `${(n / 1e3).toFixed(0)} KB`;
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h2 className="font-display text-2xl font-bold">Резервные копии</h2>
          <p className="text-muted">Дамп создаёт выделенная роль копирования. Проверочное восстановление выполняется в отдельной базе.</p>
        </div>
        <Button onClick={() => createBackup.mutate()} disabled={createBackup.isPending} size="lg">
          {createBackup.isPending ? 'Создание...' : 'Создать сейчас'}
        </Button>
      </div>

      {createBackup.isError && <p role="alert" className="text-red-400">{createBackup.error.message}</p>}
      {isLoading ? <div>Загрузка...</div> : (
        <Card>
          <table className="w-full text-sm">
            <thead>
              <tr className="text-muted">
                <th className="text-left p-2">Тип</th>
                <th className="text-left p-2 hidden md:table-cell">Имя файла</th>
                <th className="text-right p-2">Размер</th>
                <th className="text-left p-2">Статус</th>
                <th className="text-left p-2">Дата</th>
              </tr>
            </thead>
            <tbody>
              {data?.map((b) => (
                <tr key={b.id} className="border-t border-[var(--border)]">
                  <td className="p-2 font-medium">{b.backupType}</td>
                  <td className="p-2 hidden md:table-cell text-muted font-mono text-xs">{b.filePath}</td>
                  <td className="p-2 text-right tabular-nums">{formatSize(b.sizeBytes)}</td>
                  <td className="p-2"><Badge status={b.status === 'VERIFIED' ? 'APPROVED' : 'SUBMITTED'}>{b.status}</Badge></td>
                  <td className="p-2 text-muted tabular-nums">{new Date(b.createdAt).toLocaleString('ru-RU')}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      )}
    </div>
  );
}
