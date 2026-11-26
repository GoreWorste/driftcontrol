import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { Badge } from '../shared/ui/Badge';

interface Championship {
  id: string;
  name: string;
  description?: string;
  status: string;
  season: { year: number; name: string };
  stagesCount: number;
  stages: { id: string; name: string; status: string }[];
}

export function ChampionshipsPage() {
  const { data, isLoading } = useQuery({
    queryKey: ['championships'],
    queryFn: () => api<Championship[]>('/championships'),
  });

  if (isLoading) {
    return (
      <div className="flex items-center justify-center py-20">
        <div className="loader-ring" />
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <PageHeader title="Чемпионаты" subtitle="Сезоны и серии соревнований" />

      <div className="grid gap-4 stagger">
        {data?.map((c) => (
          <div key={c.id} className="glass-card p-6 group">
            <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
              <div>
                <div className="flex items-center gap-2 mb-1">
                  <h3 className="font-display text-lg font-semibold group-hover:text-brand transition-colors duration-300">{c.name}</h3>
                  <Badge status={c.status}>{c.status}</Badge>
                </div>
                <p className="text-sm text-muted">{c.season.name} · {c.stagesCount} этапов</p>
                {c.description && <p className="text-sm mt-2 text-ink/80">{c.description}</p>}
              </div>
              <div className="flex flex-wrap gap-2">
                {c.stages.map((s) => (
                  <Link
                    key={s.id}
                    to={`/stages/${s.id}`}
                    className="text-xs px-3 py-1.5 rounded-lg bg-asphalt/80 border border-[var(--border)] hover:border-brand/30 hover:bg-brand/5 hover:scale-105 transition-all duration-300"
                  >
                    {s.name}
                  </Link>
                ))}
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
