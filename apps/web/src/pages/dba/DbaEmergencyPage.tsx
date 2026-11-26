import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { Badge } from '../../shared/ui/Badge';
import { useAuth } from '../../shared/auth/AuthContext';

export function DbaEmergencyPage() {
  const [reason, setReason] = useState('');
  const qc = useQueryClient();
  const { user } = useAuth();

  const { data, isLoading } = useQuery({
    queryKey: ['dba-emergency'],
    queryFn: () => api<{ id: string; initiatorId: string; approverId: string | null; reason: string; status: string; createdAt: string; expiresAt: string | null }[]>('/dba/emergency'),
  });

  const createRequest = useMutation({
    mutationFn: (r: string) => api('/dba/emergency', { method: 'POST', body: JSON.stringify({ reason: r }) }),
    onSuccess: () => { qc.invalidateQueries({ queryKey: ['dba-emergency'] }); setReason(''); },
  });
  const decide = useMutation({
    mutationFn: ({ id, decision }: { id: string; decision: 'APPROVE' | 'REJECT' }) => api(`/dba/emergency/${id}/decision`, { method: 'POST', body: JSON.stringify({ decision }) }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['dba-emergency'] }),
  });

  return (
    <div className="space-y-6">
      <div>
        <h2 className="font-display text-2xl font-bold">Аварийный доступ (Break-glass)</h2>
        <p className="text-muted">Учебная двухсторонняя процедура: заявку подтверждают АБД и главный организатор, сессия закрывается через 60 минут. Этот прототип фиксирует согласование в аудите, но не выдаёт реальную роль PostgreSQL и не исполняет команды повышенных привилегий.</p>
      </div>

      <Card title="Создать заявку">
        <div className="space-y-4">
          <textarea
            value={reason}
            onChange={(e) => setReason(e.target.value)}
            placeholder="Причина аварийного доступа (обязательно)"
            className="w-full px-4 py-3 rounded-lg bg-asphalt border border-[var(--border)] min-h-[100px] focus:outline-none focus:ring-2 focus:ring-brand/50"
            required
          />
          <Button
            size="lg"
            variant="danger"
            disabled={!reason.trim() || createRequest.isPending}
            onClick={() => createRequest.mutate(reason)}
          >
            Запросить аварийный доступ
          </Button>
        </div>
      </Card>

      <Card title="Журнал заявок">
        {isLoading ? <div>Загрузка...</div> : (
          <div className="space-y-2">
            {data?.length === 0 && <p className="text-muted text-sm">Заявок пока нет</p>}
            {data?.map((r) => (
              <div key={r.id} className="p-4 rounded-lg bg-asphalt">
                <div className="flex items-center gap-2 mb-2">
                  <Badge status={r.status === 'PENDING' ? 'IN_REVIEW' : r.status === 'ACTIVE' ? 'APPROVED' : 'DRAFT'}>
                    {r.status}
                  </Badge>
                  <span className="text-xs text-muted tabular-nums">
                    {new Date(r.createdAt).toLocaleString('ru-RU')}
                  </span>
                </div>
                <p className="text-sm">{r.reason}</p>
                <p className="mt-1 text-xs text-muted">Инициатор: {r.initiatorId} · Подтвердил: {r.approverId ?? '—'}{r.expiresAt ? ` · До ${new Date(r.expiresAt).toLocaleString('ru-RU')}` : ''}</p>
                {r.status === 'PENDING' && r.initiatorId !== user?.id && <div className="mt-3 flex gap-2">
                  <Button disabled={decide.isPending} onClick={() => decide.mutate({ id: r.id, decision: 'APPROVE' })}>Подтвердить (учебный режим)</Button>
                  <Button variant="secondary" disabled={decide.isPending} onClick={() => decide.mutate({ id: r.id, decision: 'REJECT' })}>Отклонить</Button>
                </div>}
              </div>
            ))}
          </div>
        )}
      </Card>
      {createRequest.isError && <p role="alert" className="text-danger">{createRequest.error.message}</p>}
      {decide.isError && <p role="alert" className="text-danger">{decide.error.message}</p>}
    </div>
  );
}
