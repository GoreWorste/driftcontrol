import { PieChart, Pie, Cell, Tooltip, Legend, ResponsiveContainer } from 'recharts';
import { CHART_COLORS } from './chartTheme';

interface DataPoint { name: string; value: number }

export function PieChartWidget({ data }: { data: DataPoint[] }) {
  if (!data.length) {
    return <div className="h-full flex items-center justify-center text-muted text-sm">Нет данных</div>;
  }

  return (
    <ResponsiveContainer width="100%" height="100%">
      <PieChart>
        <Pie data={data} dataKey="value" nameKey="name" cx="50%" cy="50%" innerRadius={50} outerRadius={80} paddingAngle={3}>
          {data.map((_, i) => (
            <Cell key={i} fill={CHART_COLORS[i % CHART_COLORS.length]} />
          ))}
        </Pie>
        <Tooltip
          contentStyle={{ background: 'var(--surface)', border: '1px solid var(--border)', borderRadius: 12 }}
          labelStyle={{ color: 'var(--ink)' }}
        />
        <Legend />
      </PieChart>
    </ResponsiveContainer>
  );
}
