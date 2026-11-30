import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import {
  Trophy, FileText, Flag, Users, UsersRound, Car, Medal, Gavel, ClipboardCheck, Star,
  Database, HardDrive, Activity, Gauge, Wrench, AlertTriangle, CalendarDays,
} from 'lucide-react';
import { useAuth } from '../shared/auth/AuthContext';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { Badge } from '../shared/ui/Badge';
import { Card } from '../shared/ui/Card';
import { QueryLoader, QueryError } from '../shared/ui/QueryState';
import { ChartCard } from '../shared/charts/ChartCard';
import { PieChartWidget } from '../shared/charts/PieChartWidget';
import { BarChartWidget } from '../shared/charts/BarChartWidget';
import { toChartData } from '../shared/charts/chartTheme';

interface StageItem { id: string; name: string; status: string; eventDate: string; count: number; limit: number }

interface DashboardStats {
  role: string;
  business?: {
    applicationsByStatus: Record<string, number>;
    stagesByStatus: Record<string, number>;
    applicationsPerStage: { name: string; count: number; limit: number }[];
    applicationsByClass: Record<string, number>;
    driversByCity: Record<string, number>;
    upcomingStages: StageItem[];
    topStandings: { driver: string; points: number; championship: string }[];
    judgeWorkload: { name: string; assignedStages: number; scoreCount: number }[];
    totals: { applications: number; stages: number; championships: number; drivers: number; teams: number };
  };
  judge?: {
    stages: { id: string; name: string; status: string; eventDate: string; applications: number; scored: number }[];
    totalScores: number;
    averageScore: number | null;
  };
  driver?: {
    applicationsByStatus: Record<string, number>;
    openStages: { id: string; name: string; championship: string; track: string; eventDate: string; applied: boolean }[];
    standings: { championship: string; position: number | null; points: number; stages: number }[];
    cars: number;
    resultsTimeline: { stage: string; place: number | null; points: number }[];
  };
}

interface Stat { title: string; value: string | number; icon: typeof Trophy; link?: string; hint?: string }

const date = (value: string) => new Date(value).toLocaleDateString('ru-RU');
const shortStage = (name: string) => name.replace('Этап ', 'Э.');

function StatGrid({ items }: { items: Stat[] }) {
  return (
    <div className={`grid grid-cols-2 gap-3 sm:gap-4 ${items.length > 4 ? 'md:grid-cols-3 xl:grid-cols-6' : 'md:grid-cols-4'}`}>
      {items.map((card) => {
        const body = (
          <>
            <div className="mb-2 flex items-center justify-between gap-2">
              <p className="text-xs text-muted sm:text-sm">{card.title}</p>
              <card.icon className="shrink-0 text-brand" size={18} />
            </div>
            <p className="text-2xl font-bold tabular-nums sm:text-3xl">{card.value}</p>
            {card.hint && <p className="mt-1 text-xs text-muted">{card.hint}</p>}
          </>
        );
        return card.link
          ? <Link key={card.title} to={card.link} className="stat-card group !p-4 sm:!p-5">{body}</Link>
          : <div key={card.title} className="stat-card !p-4 sm:!p-5">{body}</div>;
      })}
    </div>
  );
}

function StageList({ title, stages, empty }: { title: string; stages: { id: string; name: string; status: string; eventDate: string; extra: string }[]; empty: string }) {
  return (
    <Card title={title} hover={false}>
      {stages.length ? (
        <ul className="divide-y divide-[var(--border)]">
          {stages.map((s) => (
            <li key={s.id} className="flex flex-wrap items-center justify-between gap-2 py-3 first:pt-0 last:pb-0">
              <div className="min-w-0">
                <Link to={`/stages/${s.id}`} className="font-medium hover:text-brand">{s.name}</Link>
                <p className="flex items-center gap-1 text-xs text-muted"><CalendarDays size={12} /> {date(s.eventDate)} · {s.extra}</p>
              </div>
              <Badge status={s.status} />
            </li>
          ))}
        </ul>
      ) : <p className="text-sm text-muted">{empty}</p>}
    </Card>
  );
}

function BusinessDashboard({ biz, isChief }: { biz: NonNullable<DashboardStats['business']>; isChief: boolean }) {
  const approved = biz.applicationsByStatus.APPROVED ?? 0;
  const pending = (biz.applicationsByStatus.SUBMITTED ?? 0) + (biz.applicationsByStatus.IN_REVIEW ?? 0);
  return (
    <>
      <StatGrid items={[
        { title: 'Чемпионаты', value: biz.totals.championships, icon: Trophy, link: '/championships' },
        { title: 'Этапы', value: biz.totals.stages, icon: Flag, link: '/stages' },
        { title: 'Заявки', value: biz.totals.applications, icon: FileText, link: '/applications' },
        { title: 'Ждут решения', value: pending, icon: ClipboardCheck, link: '/applications', hint: `допущено ${approved}` },
        { title: 'Пилоты', value: biz.totals.drivers, icon: Users },
        { title: 'Команды', value: biz.totals.teams, icon: UsersRound, link: '/teams' },
      ]} />
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <ChartCard title="Заявки по статусам"><PieChartWidget data={toChartData(biz.applicationsByStatus)} /></ChartCard>
        <ChartCard title="Этапы по статусам"><PieChartWidget data={toChartData(biz.stagesByStatus)} /></ChartCard>
        <ChartCard title="Заявки на этап" className="lg:col-span-2">
          <BarChartWidget data={biz.applicationsPerStage.map((s) => ({ name: shortStage(s.name), value: s.count }))} />
        </ChartCard>
        <ChartCard title="Допущенные заявки по классам"><PieChartWidget data={toChartData(biz.applicationsByClass ?? {})} /></ChartCard>
        <ChartCard title="Допущенные пилоты по городам">
          <BarChartWidget data={toChartData(biz.driversByCity ?? {}).sort((a, b) => b.value - a.value)} color="#818CF8" />
        </ChartCard>
        {isChief && biz.topStandings.length > 0 && (
          <ChartCard title="Топ-10 пилотов по очкам">
            <BarChartWidget data={biz.topStandings.map((s) => ({ name: s.driver, value: s.points }))} color="#E2A03F" />
          </ChartCard>
        )}
        {isChief && biz.judgeWorkload.length > 0 && (
          <ChartCard title="Оценки судей">
            <BarChartWidget data={biz.judgeWorkload.map((j) => ({ name: j.name.split(' ')[0], value: j.scoreCount }))} color="#34D399" />
          </ChartCard>
        )}
      </div>
      <StageList
        title="Ближайшие этапы"
        empty="Активных этапов нет."
        stages={(biz.upcomingStages ?? []).map((s) => ({ ...s, extra: `заявок ${s.count} из ${s.limit}` }))}
      />
    </>
  );
}

function JudgeDashboard({ judge }: { judge: NonNullable<DashboardStats['judge']> }) {
  const active = judge.stages.filter((s) => s.status === 'IN_PROGRESS');
  return (
    <>
      <StatGrid items={[
        { title: 'Назначено этапов', value: judge.stages.length, icon: Gavel, link: '/me/judging' },
        { title: 'Идут сейчас', value: active.length, icon: Flag, link: '/me/judging' },
        { title: 'Выставлено оценок', value: judge.totalScores, icon: ClipboardCheck },
        { title: 'Средний балл', value: judge.averageScore ?? '—', icon: Star },
      ]} />
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <ChartCard title="Мои оценки по этапам">
          <BarChartWidget data={judge.stages.map((s) => ({ name: shortStage(s.name), value: s.scored }))} color="#34D399" />
        </ChartCard>
        <StageList
          title="Назначенные этапы"
          empty="Назначений пока нет."
          stages={judge.stages.map((s) => ({ ...s, extra: `участников ${s.applications}, оценок ${s.scored}` }))}
        />
      </div>
    </>
  );
}

function DriverDashboard({ driver }: { driver: NonNullable<DashboardStats['driver']> }) {
  const total = Object.values(driver.applicationsByStatus ?? {}).reduce((a, b) => a + b, 0);
  const best = (driver.standings ?? []).filter((s) => s.position).sort((a, b) => a.position! - b.position!)[0];
  const points = (driver.standings ?? []).reduce((sum, s) => sum + s.points, 0);
  return (
    <>
      <StatGrid items={[
        { title: 'Мои заявки', value: total, icon: FileText, link: '/me/applications', hint: `допущено ${driver.applicationsByStatus?.APPROVED ?? 0}` },
        { title: 'Автомобили', value: driver.cars, icon: Car, link: '/me/cars' },
        { title: 'Очки за сезоны', value: points, icon: Star, link: '/me/results' },
        { title: 'Лучшее место', value: best?.position ?? '—', icon: Medal, link: '/me/results', hint: best?.championship },
      ]} />
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <ChartCard title="Мои очки по этапам">
          <BarChartWidget data={driver.resultsTimeline.map((r) => ({ name: shortStage(r.stage), value: r.points }))} color="#12A150" />
        </ChartCard>
        <ChartCard title="Мои заявки по статусам"><PieChartWidget data={toChartData(driver.applicationsByStatus ?? {})} /></ChartCard>
        <Card title="Место в зачёте" hover={false}>
          {driver.standings?.length ? (
            <ul className="divide-y divide-[var(--border)]">
              {driver.standings.map((s) => (
                <li key={s.championship} className="flex items-center justify-between gap-2 py-3 first:pt-0 last:pb-0 text-sm">
                  <span>{s.championship}</span>
                  <span className="tabular-nums text-muted"><b className="text-ink">{s.position ?? '—'}</b> место · {s.points} очк.</span>
                </li>
              ))}
            </ul>
          ) : <p className="text-sm text-muted">Результатов пока нет.</p>}
        </Card>
        <Card title="Открытая регистрация" hover={false}>
          {driver.openStages?.length ? (
            <ul className="divide-y divide-[var(--border)]">
              {driver.openStages.map((s) => (
                <li key={s.id} className="flex flex-wrap items-center justify-between gap-2 py-3 first:pt-0 last:pb-0">
                  <div className="min-w-0">
                    <p className="font-medium">{s.name}</p>
                    <p className="text-xs text-muted">{date(s.eventDate)} · {s.track}</p>
                  </div>
                  {s.applied
                    ? <Badge status="APPROVED">Заявка подана</Badge>
                    : <Link to="/me/applications" className="rounded-lg border border-brand/30 px-3 py-1.5 text-xs text-brand hover:bg-brand/10">Подать заявку</Link>}
                </li>
              ))}
            </ul>
          ) : <p className="text-sm text-muted">Сейчас нет этапов с открытой регистрацией.</p>}
        </Card>
      </div>
    </>
  );
}

interface DbaHealth {
  status: string;
  databaseRole: string;
  metrics: Record<string, { value: number; unit: string }>;
  tableCounts: Record<string, number>;
  thresholds: Record<string, { value: number; threshold: number; ok: boolean }>;
  replication: { mode: string; connectedReplicas: number };
}

function DbaDashboard() {
  const health = useQuery({ queryKey: ['dba-health'], queryFn: () => api<DbaHealth>('/dba/health') });
  const backups = useQuery({ queryKey: ['dba-backups'], queryFn: () => api<{ id: string; sizeBytes: string; status: string; createdAt: string }[]>('/dba/backups') });
  const maintenance = useQuery({ queryKey: ['dba-maintenance'], queryFn: () => api<{ jobs: { id: string; jobName: string; status: string; startedAt: string }[] }>('/dba/maintenance') });
  const emergency = useQuery({ queryKey: ['dba-emergency'], queryFn: () => api<{ id: string; status: string }[]>('/dba/emergency') });

  if (health.isLoading) return <QueryLoader />;
  if (health.isError || !health.data) return <QueryError message="Не удалось получить состояние PostgreSQL." />;
  const h = health.data;
  const lastBackup = backups.data?.[0];
  const jobs = maintenance.data?.jobs ?? [];
  const pending = emergency.data?.filter((r) => r.status === 'PENDING').length ?? 0;

  return (
    <>
      <StatGrid items={[
        { title: 'Состояние', value: h.status === 'healthy' ? 'Норма' : 'Внимание', icon: Activity, link: '/dba' },
        { title: 'Попадания в кэш', value: `${h.thresholds.cacheHitRatio?.value ?? '—'}%`, icon: Gauge, link: '/dba/performance' },
        { title: 'Соединения', value: h.metrics.active_connections?.value ?? '—', icon: Database },
        { title: 'Объём БД', value: `${h.metrics.db_size_mb.value.toFixed(1)} МБ`, icon: HardDrive },
        { title: 'Резервные копии', value: backups.data?.length ?? '—', icon: HardDrive, link: '/dba/backups', hint: lastBackup ? `последняя ${date(lastBackup.createdAt)}` : undefined },
        { title: 'Аварийные заявки', value: pending, icon: AlertTriangle, link: '/dba/emergency', hint: 'ждут второго АБД' },
      ]} />
      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <ChartCard title="Строк в таблицах (статистика PostgreSQL)">
          <BarChartWidget data={Object.entries(h.tableCounts).map(([name, value]) => ({ name, value }))} color="#818CF8" />
        </ChartCard>
        <ChartCard title="Размер резервных копий, КБ">
          <BarChartWidget data={(backups.data ?? []).slice(0, 8).reverse().map((b) => ({ name: date(b.createdAt), value: Math.round(Number(b.sizeBytes) / 1024) }))} />
        </ChartCard>
        <Card title="Последнее обслуживание" hover={false}>
          {jobs.length ? (
            <ul className="divide-y divide-[var(--border)]">
              {jobs.slice(0, 6).map((j) => (
                <li key={j.id} className="flex flex-wrap items-center justify-between gap-2 py-2.5 first:pt-0 last:pb-0 text-sm">
                  <span className="font-mono text-xs">{j.jobName}</span>
                  <span className="flex items-center gap-2 text-xs text-muted">{new Date(j.startedAt).toLocaleString('ru-RU')} <Badge status={j.status === 'SUCCESS' ? 'APPROVED' : j.status === 'RUNNING' ? 'IN_REVIEW' : 'REJECTED'}>{j.status}</Badge></span>
                </li>
              ))}
            </ul>
          ) : <p className="text-sm text-muted">Работ обслуживания ещё не было.</p>}
        </Card>
        <Card title="Инструменты АБД" hover={false}>
          <div className="grid grid-cols-1 gap-2 sm:grid-cols-2">
            {[
              { to: '/dba/backups', label: 'Создать резервную копию', icon: HardDrive },
              { to: '/dba/maintenance', label: 'VACUUM ANALYZE', icon: Wrench },
              { to: '/dba/privileges', label: 'Роли и привилегии', icon: Database },
              { to: '/dba/performance', label: 'Производительность', icon: Gauge },
            ].map((l) => (
              <Link key={l.to} to={l.to} className="flex items-center gap-2 rounded-xl border border-[var(--border)] px-3 py-2.5 text-sm hover:border-brand/40 hover:text-brand">
                <l.icon size={16} /> {l.label}
              </Link>
            ))}
            <a href="http://localhost:8080" target="_blank" rel="noreferrer" className="flex items-center gap-2 rounded-xl border border-[var(--border)] px-3 py-2.5 text-sm hover:border-brand/40 hover:text-brand sm:col-span-2">
              <Database size={16} /> Открыть Adminer
            </a>
          </div>
          <p className="mt-3 text-xs text-muted">Подключение под ролью {h.databaseRole}. Бизнес-данные (заявки, оценки, результаты) АБД недоступны.</p>
        </Card>
      </div>
    </>
  );
}

export function DashboardPage() {
  const { user, hasRole } = useAuth();
  const isDba = hasRole('DBA');
  const { data, isLoading, isError } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: () => api<DashboardStats>('/dashboard/stats'),
    enabled: !isDba,
  });

  const firstName = user?.fullName?.split(' ')[1] ?? user?.fullName ?? '';
  const subtitle = isDba ? 'Состояние PostgreSQL, резервные копии и обслуживание'
    : hasRole('JUDGE') ? 'Ваши судейские назначения и оценки'
    : hasRole('DRIVER') ? 'Ваши заявки, результаты и открытые этапы'
    : 'Аналитика сезона по всем чемпионатам';

  return (
    <div className="space-y-6 sm:space-y-8">
      <PageHeader title={`Здравствуйте, ${firstName}!`} subtitle={subtitle} />
      {isDba ? <DbaDashboard /> : isLoading ? <QueryLoader /> : isError || !data ? (
        <QueryError message="Не удалось загрузить дашборд. Проверьте, что API запущен." />
      ) : (
        <>
          {data.business && <BusinessDashboard biz={data.business} isChief={hasRole('CHIEF_ORGANIZER')} />}
          {data.judge && <JudgeDashboard judge={data.judge} />}
          {data.driver && <DriverDashboard driver={data.driver} />}
          {!data.business && !data.judge && !data.driver && (
            <div className="glass-card p-8 text-center text-muted">
              Нет данных для отображения. Перейдите в <Link to="/me" className="text-brand hover:underline">личный кабинет</Link>.
            </div>
          )}
        </>
      )}
    </div>
  );
}
