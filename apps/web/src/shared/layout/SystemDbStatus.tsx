import { useQuery } from '@tanstack/react-query';
import { Database, ExternalLink, AlertTriangle } from 'lucide-react';

interface HealthResponse {
  status: string;
  database?: {
    connected: boolean;
    host: string;
    port: string;
    name: string;
    latencyMs?: number;
    serverVersion?: string;
    migrationsApplied?: number;
    tableCounts?: { users: number; stages: number; applications: number; championships: number };
    error?: string;
  };
  adminerUrl?: string;
}

async function fetchHealth(): Promise<HealthResponse> {
  const res = await fetch('/api/health');
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    return {
      status: 'unavailable',
      database: {
        connected: false,
        host: '—',
        port: '—',
        name: '—',
        error: typeof body.message === 'string' ? body.message : 'API или БД недоступны',
      },
    };
  }
  return body as HealthResponse;
}

export function SystemDbStatus() {
  const { data } = useQuery({
    queryKey: ['system-health'],
    queryFn: fetchHealth,
    refetchInterval: 30_000,
    retry: 1,
  });

  const db = data?.database;
  const ok = data?.status === 'ok' && db?.connected;

  if (!data) {
    return (
      <div className="text-xs text-muted flex items-center gap-2">
        <Database size={14} className="animate-pulse" />
        Проверка подключения к БД…
      </div>
    );
  }

  return (
    <div
      className={`rounded-xl border px-3 py-2 text-xs flex flex-wrap items-center gap-x-3 gap-y-1 ${
        ok ? 'border-emerald-500/30 bg-emerald-500/5' : 'border-amber-500/40 bg-amber-500/10'
      }`}
      title="Статус из GET /api/health — реальный запрос к PostgreSQL"
    >
      {ok ? <Database size={14} className="text-emerald-500 shrink-0" /> : <AlertTriangle size={14} className="text-amber-500 shrink-0" />}
      <span className={ok ? 'text-emerald-700 dark:text-emerald-300' : 'text-amber-800 dark:text-amber-200'}>
        {ok ? 'БД подключена' : 'БД недоступна'}
      </span>
      {ok && db && (
        <>
          <span className="text-muted tabular-nums">
            {db.host}:{db.port}/{db.name}
          </span>
          <span className="text-muted">{db.serverVersion}</span>
          <span className="text-muted tabular-nums">{db.latencyMs} ms</span>
          <span className="text-muted tabular-nums">
            users {db.tableCounts?.users ?? 0} · stages {db.tableCounts?.stages ?? 0} · apps {db.tableCounts?.applications ?? 0}
          </span>
          <span className="text-muted">миграций: {db.migrationsApplied ?? 0}</span>
        </>
      )}
      {!ok && db?.error && <span className="text-amber-700 dark:text-amber-200">{db.error}</span>}
      {data.adminerUrl && (
        <a
          href={data.adminerUrl}
          target="_blank"
          rel="noreferrer"
          className="inline-flex items-center gap-1 text-brand hover:underline ml-auto"
        >
          Adminer <ExternalLink size={12} />
        </a>
      )}
    </div>
  );
}
