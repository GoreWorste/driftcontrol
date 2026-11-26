import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { BarChart3, Download, Flag, Trophy } from 'lucide-react';
import { api } from '../../shared/api/client';
import { PageHeader } from '../../shared/ui/PageHeader';
import { Button } from '../../shared/ui/Button';
import { QueryLoader } from '../../shared/ui/QueryState';
import { ChartCard } from '../../shared/charts/ChartCard';
import { PieChartWidget } from '../../shared/charts/PieChartWidget';
import { BarChartWidget } from '../../shared/charts/BarChartWidget';
import { toChartData } from '../../shared/charts/chartTheme';
import { downloadCsv } from '../../shared/utils/csv';

interface DashboardStats {
  business?: {
    applicationsByStatus: Record<string, number>;
    stagesByStatus: Record<string, number>;
    applicationsPerStage: { name: string; count: number; limit: number }[];
    topStandings: { driver: string; points: number; championship: string }[];
    judgeWorkload: { name: string; assignedStages: number; scoreCount: number }[];
    totals: { championships: number; stages: number; applications: number };
  };
}

export function MeReportsPage() {
  const report = useQuery({ queryKey:['report-summary'],queryFn:()=>api<{generatedAt:string;applicationsByStatus:{status:string;count:number}[]}>('/reports/summary'),retry:false });
  const { data, isLoading } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: () => api<DashboardStats>('/dashboard/stats'),
  });

  if (isLoading) return <QueryLoader />;

  const biz = data?.business;
  const appData = biz ? toChartData(biz.applicationsByStatus) : [];
  const stageData = biz ? toChartData(biz.stagesByStatus) : [];
  const perStage = biz?.applicationsPerStage.map((s) => ({ name: s.name.replace('Этап ', 'Э.'), value: s.count })) ?? [];
  const top = biz?.topStandings.map((s) => ({ name: s.driver.split(' ')[0], value: s.points })) ?? [];
  const judgeLoad = biz?.judgeWorkload.map((judge) => ({ name: judge.name, value: judge.scoreCount })) ?? [];
  const exportCsv = () => {
    if (!biz) return;
    const rows: unknown[][] = [];
    Object.entries(biz.applicationsByStatus).forEach(([status, count]) => rows.push(['Заявки по статусам', status, count, '']));
    Object.entries(biz.stagesByStatus).forEach(([status, count]) => rows.push(['Этапы по статусам', status, count, '']));
    biz.applicationsPerStage.forEach((item) => rows.push(['Заявки по этапам', item.name, item.count, `Лимит: ${item.limit}`]));
    biz.judgeWorkload.forEach((item) => rows.push(['Загрузка судей', item.name, item.scoreCount, `Назначено этапов: ${item.assignedStages}`]));
    biz.topStandings.forEach((item) => rows.push(['Зачёт чемпионата', item.driver, item.points, item.championship]));
    downloadCsv('driftcontrol-management-reports.csv', ['Отчёт', 'Показатель', 'Значение', 'Комментарий'], rows);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Отчёты и аналитика"
        subtitle={`${biz?.totals.championships ?? 0} чемпионатов · ${biz?.totals.stages ?? 0} этапов · ${biz?.totals.applications ?? 0} заявок`}
        action={<div className="flex items-center gap-3"><Button variant="secondary" onClick={exportCsv} disabled={!biz}><Download size={16} className="mr-2" /> CSV отчётов</Button><BarChart3 className="text-brand" size={24} /></div>}
      />
      <div className="glass rounded-xl p-4">
        <h3 className="font-semibold">Сводка сервиса отчётности</h3>
        {report.isLoading ? <p>Загрузка...</p> : report.isError ? <p role="alert">Сводка временно недоступна. Основные графики доступны ниже.</p> : <p>{report.data?.applicationsByStatus.map(s=>`${s.status}: ${s.count}`).join(' · ')}</p>}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <ChartCard title="Распределение заявок">
          <PieChartWidget data={appData} />
        </ChartCard>
        <ChartCard title="Статусы этапов">
          <PieChartWidget data={stageData} />
        </ChartCard>
        <ChartCard title="Заявки по этапам">
          <BarChartWidget data={perStage} />
        </ChartCard>
        <ChartCard title="Рейтинг пилотов">
          <BarChartWidget data={top} color="#E2A03F" />
        </ChartCard>
        <ChartCard title="Загрузка судей — выставленные оценки">
          <BarChartWidget data={judgeLoad} color="#12A150" />
        </ChartCard>
      </div>

      <div className="flex flex-wrap gap-2">
        <Link to="/championships"><Button variant="secondary"><Trophy size={16} className="mr-2" /> Чемпионаты</Button></Link>
        <Link to="/stages"><Button variant="secondary"><Flag size={16} className="mr-2" /> Этапы</Button></Link>
      </div>
    </div>
  );
}
