import { useQuery } from '@tanstack/react-query';
import { Check, X } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { QueryError, QueryLoader } from '../../shared/ui/QueryState';

export function DbaPrivilegesPage() {
  const { data, isLoading, isError } = useQuery({
    queryKey: ['dba-privileges'],
    queryFn: () => api<{
      databaseRole: string;
      roles: { name: string; type: string; description: string }[];
      securityChecks: { name: string; passed: boolean }[];
    }>('/dba/privileges'),
  });

  if (isLoading) return <QueryLoader />;
  if (isError || !data) return <QueryError />;

  return (
    <div className="space-y-6">
      <div>
        <h2 className="font-display text-2xl font-bold">Роли и привилегии СУБД</h2>
        <p className="text-muted">Подключение панели под ролью <code>{data.databaseRole}</code></p>
      </div>

      <Card title="Проверки безопасности">
        <div className="space-y-2">
          {data?.securityChecks.map((c) => (
            <div key={c.name} className="flex items-center gap-3 p-3 rounded-lg bg-asphalt">
              {c.passed ? <Check className="text-success" size={20} /> : <X className="text-danger" size={20} />}
              <span className="text-sm">{c.name}</span>
            </div>
          ))}
        </div>
      </Card>

      <Card title="Роли PostgreSQL">
        <div className="space-y-3">
          {data?.roles.map((r) => (
            <div key={r.name} className="p-4 rounded-lg bg-asphalt">
              <div className="flex items-center gap-2 mb-1">
                <span className="font-mono font-medium text-brand">{r.name}</span>
                <span className="text-xs px-2 py-0.5 rounded bg-surface text-muted">{r.type}</span>
              </div>
              <p className="text-sm text-muted">{r.description}</p>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}
