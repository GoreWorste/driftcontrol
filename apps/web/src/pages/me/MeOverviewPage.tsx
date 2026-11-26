import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { QueryLoader } from '../../shared/ui/QueryState';
import { ChartCard } from '../../shared/charts/ChartCard';
import { PieChartWidget } from '../../shared/charts/PieChartWidget';
import { BarChartWidget } from '../../shared/charts/BarChartWidget';
import { toChartData } from '../../shared/charts/chartTheme';
import { useAuth } from '../../shared/auth/AuthContext';

interface CabinetData {
  kind: string;
  profileComplete: boolean;
  lastLoginAt: string | null;
  stats: Record<string, number | null>;
  links: { to: string; label: string }[];
}

interface DashboardStats {
  business?: { applicationsByStatus: Record<string, number> };
  driver?: { resultsTimeline: { stage: string; points: number }[] };
}

export function MeOverviewPage() {
  const { hasRole } = useAuth();

  const { data, isLoading } = useQuery({
    queryKey: ['me-cabinet'],
    queryFn: () => api<CabinetData>('/me/cabinet'),
  });

  const { data: stats } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: () => api<DashboardStats>('/dashboard/stats'),
  });

  if (isLoading) return <QueryLoader />;

  const appChart = stats?.business ? toChartData(stats.business.applicationsByStatus) : [];
  const driverChart = stats?.driver?.resultsTimeline.map((r) => ({
    name: r.stage.replace('Этап ', 'Э.'),
    value: r.points,
  })) ?? [];

  return (
    <div className="space-y-6">
      {hasRole('DRIVER') && data && !data.profileComplete && (
        <div className="rounded-xl border border-warning/40 bg-warning/10 p-4 text-sm">
          Профиль пилота не заполнен.
          <Link to="/me/profile" className="text-brand hover:underline ml-2">Заполнить →</Link>
        </div>
      )}

      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        {Object.entries(data?.stats ?? {}).map(([key, value]) => {
          const labels: Record<string, string> = {
            pendingApplications: 'На рассмотрении', openRegistrations: 'Открыта регистрация',
            championships: 'Чемпионатов', applications: 'Заявок', cars: 'Автомобилей',
            bestPlace: 'Лучшее место', championshipPosition: 'Позиция', activeStages: 'Активных этапов',
            approvedApplications: 'Допущено', stages: 'Этапов', backups: 'Бэкапов',
          };
          return (
            <Card key={key} hover={false}>
              <p className="text-2xl font-bold tabular-nums">{value ?? '—'}</p>
              <p className="text-xs text-muted mt-1">{labels[key] ?? key}</p>
            </Card>
          );
        })}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {appChart.length > 0 && (
          <ChartCard title="Заявки по статусам">
            <PieChartWidget data={appChart} />
          </ChartCard>
        )}
        {driverChart.length > 0 && (
          <ChartCard title="Мои результаты">
            <BarChartWidget data={driverChart} color="#12A150" />
          </ChartCard>
        )}
      </div>

      {data?.links && (
        <Card title="Быстрые ссылки" hover={false}>
          <div className="flex flex-wrap gap-2">
            {data.links.map((link) => (
              <Link key={link.to} to={link.to}>
                <Button variant="secondary">{link.label}</Button>
              </Link>
            ))}
          </div>
        </Card>
      )}
    </div>
  );
}
