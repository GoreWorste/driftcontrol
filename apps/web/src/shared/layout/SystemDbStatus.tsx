import { useQuery } from '@tanstack/react-query';
import { Activity, AlertTriangle } from 'lucide-react';

export function SystemDbStatus() {
  const health = useQuery({
    queryKey: ['system-health'],
    queryFn: async ({ signal }) => {
      const response = await fetch('/api/health', { signal });
      if (!response.ok) throw new Error('Сервис недоступен');
      return true;
    },
    refetchInterval: 30_000,
    retry: 1,
  });
  const status = health.isPending ? 'Проверяем доступность сервиса…'
    : health.isError ? 'Сервис временно недоступен' : 'Сервис доступен';

  return (
    <div className="flex items-center gap-2 text-xs text-muted" role="status">
      {health.isError ? <AlertTriangle size={14} className="text-amber-500" />
        : <Activity size={14} className={health.isPending ? 'animate-pulse' : 'text-emerald-500'} />}
      {status}
    </div>
  );
}
