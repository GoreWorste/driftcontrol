import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer, CartesianGrid } from 'recharts';
import { CHART_COLORS } from './chartTheme';

interface DataPoint { name: string; value: number }

export function LineChartWidget({ data, color = CHART_COLORS[0] }: { data: DataPoint[]; color?: string }) {
  if (!data.length) {
    return <div className="h-full flex items-center justify-center text-muted text-sm">Нет данных</div>;
  }

  return (
    <ResponsiveContainer width="100%" height="100%">
      <LineChart data={data} margin={{ top: 8, right: 8, left: 0, bottom: 8 }}>
        <CartesianGrid strokeDasharray="3 3" stroke="var(--border)" />
        <XAxis dataKey="name" tick={{ fill: 'var(--muted)', fontSize: 11 }} />
        <YAxis tick={{ fill: 'var(--muted)', fontSize: 11 }} />
        <Tooltip
          contentStyle={{ background: 'var(--surface)', border: '1px solid var(--border)', borderRadius: 12 }}
          labelStyle={{ color: 'var(--ink)' }}
        />
        <Line type="monotone" dataKey="value" stroke={color} strokeWidth={2} dot={{ r: 4 }} activeDot={{ r: 6 }} />
      </LineChart>
    </ResponsiveContainer>
  );
}
