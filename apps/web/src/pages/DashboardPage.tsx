import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { Trophy, FileText, Flag, Database, ArrowRight } from 'lucide-react';
import { useAuth } from '../shared/auth/AuthContext';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { QueryLoader, QueryError } from '../shared/ui/QueryState';
import { ChartCard } from '../shared/charts/ChartCard';
import { PieChartWidget } from '../shared/charts/PieChartWidget';
import { BarChartWidget } from '../shared/charts/BarChartWidget';
import { LineChartWidget } from '../shared/charts/LineChartWidget';
import { toChartData } from '../shared/charts/chartTheme';

interface DashboardStats {
  role: string;
  business?: {
    applicationsByStatus: Record<string, number>;
    stagesByStatus: Record<string, number>;
    applicationsPerStage: { name: string; count: number; limit: number }[];
    topStandings: { driver: string; points: number; championship: string }[];
    totals: { applications: number; stages: number; championships: number };
  };
  dba?: {
    metrics: Record<string, { value: number; at: string }[]>;
    tableCounts: Record<string, number>;
  };
  driver?: {
    resultsTimeline: { stage: string; place: number | null; points: number }[];
  };
}

export function DashboardPage() {
  const { user, hasRole, hasPermission } = useAuth();

  const { data, isLoading, isError } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: () => api<DashboardStats>('/dashboard/stats'),
  });

  if (isLoading) return <QueryLoader />;
  if (isError) return <QueryError message="Не удалось загрузить дашборд. Проверьте, что API запущен." />;

  if (hasRole('DBA') && data?.dba) {
    const tableData = Object.entries(data.dba.tableCounts).map(([name, value]) => ({
      name, value,
    }));
    const cacheData = (data.dba.metrics.cache_hit_ratio ?? []).map((m, i) => ({
      name: `#${i + 1}`, value: m.value,
    }));

    return (
      <div className="space-y-8">
        <PageHeader title="Панель администратора БД" subtitle="Мониторинг инфраструктуры" />
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <ChartCard title="Строки в таблицах">
            <BarChartWidget data={tableData} />
          </ChartCard>
          <ChartCard title="Cache Hit Ratio">
            <LineChartWidget data={cacheData} color="#12A150" />
          </ChartCard>
        </div>
        <Link to="/dba" className="inline-flex items-center gap-2 text-brand font-medium hover:gap-3 transition-all">
          <Database size={18} /> Панель АБД <ArrowRight size={16} />
        </Link>
      </div>
    );
  }

  const biz = data?.business;
  const driver = data?.driver;

  const statCards = [
    hasPermission('championship.read') && { title: 'Чемпионаты', value: biz?.totals.championships ?? 0, icon: Trophy, link: '/championships' },
    hasPermission('application.read') && { title: 'Заявки', value: biz?.totals.applications ?? 0, icon: FileText, link: '/applications' },
    hasPermission('stage.read') && { title: 'Этапы', value: biz?.totals.stages ?? 0, icon: Flag, link: '/stages' },
  ].filter(Boolean) as { title: string; value: number; icon: typeof Trophy; link: string }[];

  const appStatusData = biz ? toChartData(biz.applicationsByStatus) : [];
  const stageStatusData = biz ? toChartData(biz.stagesByStatus) : [];
  const perStageData = biz?.applicationsPerStage.map((s) => ({ name: s.name.replace('Этап ', 'Э.'), value: s.count })) ?? [];
  const standingsData = biz?.topStandings.map((s) => ({ name: s.driver.split(' ')[0], value: s.points })) ?? [];
  const driverResults = driver?.resultsTimeline.map((r) => ({ name: r.stage.replace('Этап ', 'Э.'), value: r.points })) ?? [];

  return (
    <div className="space-y-8">
      <PageHeader
        title={`Привет, ${user?.fullName?.split(' ')[0] ?? 'пилот'}!`}
        subtitle="Аналитика текущего сезона"
      />

      {statCards.length > 0 && (
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          {statCards.map((card) => (
            <Link key={card.link} to={card.link} className="stat-card group">
              <div className="flex items-center justify-between mb-2">
                <p className="text-sm text-muted">{card.title}</p>
                <card.icon className="text-brand" size={20} />
              </div>
              <p className="text-3xl font-bold tabular-nums">{card.value}</p>
            </Link>
          ))}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {biz && (
          <>
            <ChartCard title="Заявки по статусам">
              <PieChartWidget data={appStatusData} />
            </ChartCard>
            <ChartCard title="Этапы по статусам">
              <PieChartWidget data={stageStatusData} />
            </ChartCard>
            <ChartCard title="Заявки на этап">
              <BarChartWidget data={perStageData} />
            </ChartCard>
            <ChartCard title="Топ пилотов (очки)">
              <BarChartWidget data={standingsData} color="#E2A03F" />
            </ChartCard>
          </>
        )}
        {driverResults.length > 0 && (
          <ChartCard title="Мои очки по этапам" className="lg:col-span-2">
            <BarChartWidget data={driverResults} color="#12A150" />
          </ChartCard>
        )}
      </div>

      {!biz && !driverResults.length && (
        <div className="glass-card p-8 text-center text-muted">
          <p>Нет данных для отображения. Перейдите в <Link to="/me" className="text-brand hover:underline">личный кабинет</Link>.</p>
        </div>
      )}
    </div>
  );
}
