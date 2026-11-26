import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, CartesianGrid } from 'recharts';
import { CHART_COLORS } from './chartTheme';

interface DataPoint { name: string; value: number; [key: string]: string | number }

export function BarChartWidget({ data, dataKey = 'value', color = CHART_COLORS[0] }: {
  data: DataPoint[];
  dataKey?: string;
  color?: string;
}) {
  if (!data.length) {
    return <div className="h-full flex items-center justify-center text-muted text-sm">Нет данных</div>;
  }

  return (
    <ResponsiveContainer width="100%" height="100%">
      <BarChart data={data} margin={{ top: 8, right: 8, left: 0, bottom: 24 }}>
        <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" />
        <XAxis dataKey="name" tick={{ fill: 'var(--muted)', fontSize: 11 }} angle={-20} textAnchor="end" height={60} />
        <YAxis tick={{ fill: 'var(--muted)', fontSize: 11 }} />
        <Tooltip
          contentStyle={{ background: 'var(--surface)', border: '1px solid var(--border)', borderRadius: 12 }}
          labelStyle={{ color: 'var(--ink)' }}
        />
        <Bar dataKey={dataKey} fill={color} radius={[6, 6, 0, 0]} />
      </BarChart>
    </ResponsiveContainer>
  );
}
