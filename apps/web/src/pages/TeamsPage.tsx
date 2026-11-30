import { useQuery } from '@tanstack/react-query';
import { Network, UserRound, Users } from 'lucide-react';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { QueryError, QueryLoader } from '../shared/ui/QueryState';

interface Team {
  id: string;
  name: string;
  city: string | null;
  foundedYear: number | null;
  coach: { id: string; fullName: string; experienceYears: number | null };
  members: { id: string; name: string; licenseNo: string | null; role: string; joinedAt: string }[];
}

export function TeamsPage() {
  const query = useQuery({ queryKey: ['teams'], queryFn: () => api<Team[]>('/teams') });
  if (query.isLoading) return <QueryLoader />;
  if (query.isError) return <QueryError message="Не удалось загрузить команды. Проверьте подключение к API." />;

  const totalDrivers = query.data?.reduce((total, team) => total + team.members.length, 0) ?? 0;
  const teamCountByDriver = new Map<string, number>();
  query.data?.forEach((team) => team.members.forEach((member) => {
    teamCountByDriver.set(member.id, (teamCountByDriver.get(member.id) ?? 0) + 1);
  }));
  const multiTeamDrivers = [...teamCountByDriver.values()].filter((count) => count > 1).length;
  return (
    <div className="space-y-6">
      <PageHeader title="Команды и тренеры" subtitle={`${query.data?.length ?? 0} команд · ${totalDrivers} связей M:N · ${multiTeamDrivers} пилотов состоят в нескольких командах`} />
      <div className="grid gap-3 md:grid-cols-3">
        <div className="glass rounded-2xl border border-[var(--border)] p-4">
          <div className="flex items-center gap-2 text-brand"><UserRound size={18} /><b>1 : 1</b></div>
          <p className="mt-2 text-sm">У каждой команды один тренер. Уникальный FK: <code>teams.coach_id</code>.</p>
        </div>
        <div className="glass rounded-2xl border border-[var(--border)] p-4">
          <div className="flex items-center gap-2 text-brand"><Network size={18} /><b>M : M</b></div>
          <p className="mt-2 text-sm">Одна команда включает несколько пилотов, а один пилот может состоять в нескольких командах. Каждая пара хранится отдельной строкой в <code>team_members</code>.</p>
        </div>
        <div className="glass rounded-2xl border border-[var(--border)] p-4">
          <div className="flex items-center gap-2 text-brand"><Users size={18} /><b>1 : M</b></div>
          <p className="mt-2 text-sm">В реализации M:N раскрыта двумя связями 1:M: <code>teams → team_members</code> и <code>drivers → team_members</code>.</p>
        </div>
      </div>
      <div className="grid gap-4 xl:grid-cols-2">
        {query.data?.map((team) => (
          <article key={team.id} className="glass-card p-5">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <h2 className="font-display text-xl font-semibold">{team.name}</h2>
                <p className="mt-1 text-sm text-muted">{team.city || 'Город не указан'}{team.foundedYear ? ` · основана в ${team.foundedYear}` : ''}</p>
              </div>
              <span className="rounded-full bg-brand/10 px-3 py-1 text-sm text-brand">{team.members.length} пилотов</span>
            </div>
            <div className="mt-4 flex items-center gap-3 rounded-xl border border-[var(--border)] bg-asphalt/50 p-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand/10 text-brand"><UserRound size={20} /></div>
              <div>
                <p className="text-xs uppercase tracking-wide text-muted">Тренер · связь 1:1</p>
                <p className="font-medium">{team.coach.fullName}</p>
                {team.coach.experienceYears !== null && <p className="text-xs text-muted">Опыт: {team.coach.experienceYears} лет</p>}
              </div>
            </div>
            <details className="mt-4 group">
              <summary className="flex cursor-pointer list-none items-center justify-between text-sm font-medium">
                <span className="flex items-center gap-2"><Users size={16} className="text-brand" />Состав команды · team_members (M:N)</span>
                <span className="text-xs text-muted group-open:hidden">Показать</span>
                <span className="hidden text-xs text-muted group-open:inline">Скрыть</span>
              </summary>
              <div className="mt-3 max-h-64 space-y-2 overflow-y-auto pr-1">
                {team.members.map((member) => (
                  <div key={member.id} className="flex items-center justify-between rounded-lg bg-asphalt/40 px-3 py-2 text-sm">
                    <span>{member.name}</span>
                    <span className="text-xs text-muted">{member.role === 'CAPTAIN' ? 'Капитан' : 'Пилот'}{member.licenseNo ? ` · ${member.licenseNo}` : ''}</span>
                  </div>
                ))}
                {team.members.length === 0 && <p className="text-sm text-muted">В команде пока нет активных пилотов.</p>}
              </div>
            </details>
          </article>
        ))}
      </div>
    </div>
  );
}
