import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { Badge } from '../shared/ui/Badge';
import { useAuth } from '../shared/auth/AuthContext';
import { Button } from '../shared/ui/Button';
import { STATUS_LABELS } from '../shared/charts/chartTheme';

const actionClass = 'whitespace-nowrap rounded-lg border border-[var(--border)] px-3 py-1.5 text-xs hover:bg-brand/10 hover:border-brand/30 disabled:opacity-40';

const STATUSES = ['', 'SUBMITTED', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'DRAFT'];

export function ApplicationsPage() {
  const { hasPermission, hasRole } = useAuth();
  const qc = useQueryClient();
  const [reason,setReason] = useState('');
  const [comment,setComment] = useState('');
  const change = useMutation({ mutationFn:({id,status}:{id:string;status:string})=>api(`/applications/${id}/status`,{method:'PATCH',body:JSON.stringify({status,reason})}), onSuccess:()=>{qc.invalidateQueries({queryKey:['applications']});qc.invalidateQueries({queryKey:['dashboard-stats']});} });
  const edit = useMutation({ mutationFn:({id,archive}:{id:string;archive?:boolean})=>api(`/applications/${id}`,{method:archive?'DELETE':'PATCH',body:archive?undefined:JSON.stringify({comment})}),onSuccess:()=>qc.invalidateQueries({queryKey:['applications']}) });
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(1);

  const { data, isLoading } = useQuery({
    queryKey: ['applications', status, page],
    queryFn: () => api<{
      items: { id: string; carNumber: number; driver: string; car: string; status: string; statusName: string; stage: string; submittedAt: string }[];
      total: number; page: number; size: number;
    }>(`/applications?status=${status}&page=${page}&size=25`),
  });

  const totalPages = data ? Math.ceil(data.total / data.size) : 1;

  return (
    <div className="space-y-6">
      <PageHeader title="Реестр заявок" subtitle={`Всего: ${data?.total ?? '...'}`} action={hasPermission('import.manage') ? <Link to="/imports/applications"><Button>Импорт CSV</Button></Link> : undefined} />
      {hasPermission('application.approve') && <label className="block">Причина решения<input className="input-field mt-1" maxLength={1000} value={reason} onChange={e=>setReason(e.target.value)} placeholder="Обязательна при отклонении"/></label>}
      {hasRole('DRIVER') && <label className="block">Комментарий к своей заявке<input className="input-field mt-1" maxLength={1000} value={comment} onChange={e=>setComment(e.target.value)}/></label>}
      {(change.isError || edit.isError) && <p role="alert" className="text-red-400">{change.error?.message || edit.error?.message}</p>}

      <div className="flex flex-wrap gap-2 animate-fade-in-up">
        {STATUSES.map((s) => (
          <button
            key={s || 'all'}
            onClick={() => { setStatus(s); setPage(1); }}
            className={`px-4 py-1.5 rounded-full text-xs font-medium transition-all duration-300 ${
              status === s
                ? 'bg-brand text-white shadow-glow-sm scale-105'
                : 'glass hover:border-brand/30 hover:scale-105'
            }`}
          >
            {s ? STATUS_LABELS[s] : 'Все'}
          </button>
        ))}
      </div>

      {isLoading ? (
        <div className="flex justify-center py-16"><div className="loader-ring" /></div>
      ) : (
        <>
          <div className="glass rounded-2xl overflow-hidden animate-fade-in-up">
            <table className="w-full text-sm">
              <thead className="bg-asphalt/80">
                <tr>
                  <th className="text-left p-4 font-medium">№</th>
                  <th className="text-left p-4 font-medium">Пилот</th>
                  <th className="text-left p-4 font-medium hidden md:table-cell">Авто</th>
                  <th className="text-left p-4 font-medium hidden lg:table-cell">Этап</th>
                  <th className="text-left p-4 font-medium">Статус</th>
                  <th className="text-left p-4 font-medium hidden sm:table-cell">Подана</th>
                  <th className="text-left p-4 font-medium">Действия</th>
                </tr>
              </thead>
              <tbody>
                {data?.items.map((a) => (
                  <tr key={a.id} className="border-t border-[var(--border)] table-row-hover">
                    <td className="p-4 tabular-nums font-medium">{a.carNumber}</td>
                    <td className="p-4">{a.driver}</td>
                    <td className="p-4 hidden md:table-cell text-muted">{a.car}</td>
                    <td className="p-4 hidden lg:table-cell text-muted">{a.stage}</td>
                    <td className="p-4"><Badge status={a.status}>{a.statusName}</Badge></td>
                    <td className="p-4 hidden sm:table-cell text-muted tabular-nums">
                      {a.submittedAt ? new Date(a.submittedAt).toLocaleDateString('ru-RU') : '—'}
                    </td>
                    <td className="p-4"><div className="flex flex-wrap gap-2">
                      {hasPermission('application.approve') && ['SUBMITTED','IN_REVIEW','NEEDS_CORRECTION'].includes(a.status) && <><button className={actionClass} disabled={change.isPending} onClick={()=>change.mutate({id:a.id,status:'APPROVED'})}>Одобрить</button><button className={actionClass} disabled={change.isPending || !reason.trim()} onClick={()=>change.mutate({id:a.id,status:'REJECTED'})}>Отклонить</button></>}
                      {hasRole('DRIVER') && ['DRAFT','SUBMITTED','NEEDS_CORRECTION'].includes(a.status) && <><button className={actionClass} disabled={edit.isPending} onClick={()=>edit.mutate({id:a.id})}>Сохранить комментарий</button><button className={actionClass} disabled={edit.isPending} onClick={()=>{if(window.confirm('Отозвать заявку?'))edit.mutate({id:a.id,archive:true});}}>Отозвать</button></>}
                    </div></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {totalPages > 1 && (
            <div className="flex gap-2 justify-center animate-fade-in">
              <button disabled={page <= 1} onClick={() => setPage(page - 1)} className="px-4 py-2 rounded-xl glass text-sm disabled:opacity-40 hover:border-brand/30 transition-all">←</button>
              <span className="text-sm text-muted py-2 tabular-nums">{page} / {totalPages}</span>
              <button disabled={page >= totalPages} onClick={() => setPage(page + 1)} className="px-4 py-2 rounded-xl glass text-sm disabled:opacity-40 hover:border-brand/30 transition-all">→</button>
            </div>
          )}
        </>
      )}
    </div>
  );
}
