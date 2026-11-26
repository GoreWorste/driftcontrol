import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { FileText, Flag, Trophy } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';

export function MeWorkPage() {
  const { data: cabinet } = useQuery({
    queryKey: ['me-cabinet'],
    queryFn: () => api<{ stats: { pendingApplications: number; openRegistrations: number; championships: number } }>('/me/cabinet'),
  });

  const stats = cabinet?.stats;

  return (
    <div className="space-y-6">
      <p className="text-muted">Рабочая область организатора — быстрый доступ к текущим задачам</p>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <Card title="Заявки на рассмотрении" action={<FileText className="text-brand" size={20} />}>
          <p className="text-3xl font-bold tabular-nums mb-3">{stats?.pendingApplications ?? '—'}</p>
          <Link to="/applications"><Button variant="secondary" className="w-full">Открыть реестр</Button></Link>
        </Card>
        <Card title="Открыта регистрация" action={<Flag className="text-brand" size={20} />}>
          <p className="text-3xl font-bold tabular-nums mb-3">{stats?.openRegistrations ?? '—'}</p>
          <Link to="/stages"><Button variant="secondary" className="w-full">Этапы</Button></Link>
        </Card>
        <Card title="Чемпионаты" action={<Trophy className="text-brand" size={20} />}>
          <p className="text-3xl font-bold tabular-nums mb-3">{stats?.championships ?? '—'}</p>
          <Link to="/championships"><Button variant="secondary" className="w-full">Чемпионаты</Button></Link>
        </Card>
      </div>
    </div>
  );
}
