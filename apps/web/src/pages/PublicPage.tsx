import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Trophy, Flag, LogIn } from 'lucide-react';
import { api } from '../shared/api/client';
import { Card } from '../shared/ui/Card';
import { Badge } from '../shared/ui/Badge';
import { SystemDbStatus } from '../shared/layout/SystemDbStatus';

interface PublicChampionship { id: string; name: string; stages: { id: string; name: string; eventDate: string; city: string; track: string; results: { place: number | null; driver: string; qualification: number | null; points: number | null }[] }[] }

export function PublicPage() {
  const { data, isLoading, isError } = useQuery({ queryKey: ['public-results'], queryFn: () => api<{ championships: PublicChampionship[] }>('/public') });
  return <div className="min-h-screen bg-asphalt text-ink">
    <header className="sticky top-0 z-10 border-b border-[var(--border)] bg-surface/90 px-5 py-4 backdrop-blur space-y-3">
      <div className="mx-auto flex max-w-6xl items-center justify-between"><Link to="/public" className="font-display text-xl font-bold"><span className="text-brand">Drift</span>Control</Link><Link to="/login" className="inline-flex items-center gap-2 text-sm text-brand hover:underline"><LogIn size={16} /> Войти</Link></div>
      <div className="mx-auto max-w-6xl"><SystemDbStatus /></div>
    </header>
    <main className="mx-auto max-w-6xl space-y-8 px-4 py-10 md:px-8">
      <section className="glass-card overflow-hidden p-7 md:p-10"><div className="max-w-3xl"><p className="mb-3 text-sm uppercase tracking-[0.22em] text-brand">Автомобильный спорт · DriftControl</p><h1 className="font-display text-3xl font-bold md:text-5xl">Чемпионаты и опубликованные результаты</h1><p className="mt-4 text-muted">Публичная витрина показывает только опубликованные этапы и итоговые протоколы.</p></div></section>
      {isLoading && <p>Загрузка календаря…</p>}
      {isError && <p role="alert" className="text-danger">Публичные результаты временно недоступны.</p>}
      {!isLoading && !isError && !data?.championships.length && <Card><p className="text-muted">Опубликованных этапов пока нет.</p></Card>}
      {data?.championships.map((championship) => <section key={championship.id} className="space-y-4">
        <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><Trophy className="text-brand" /> {championship.name}</h2>
        <div className="grid gap-5 lg:grid-cols-2">{championship.stages.map((stage) => <Card key={stage.id} title={stage.name} action={<Badge status="APPROVED">Опубликован</Badge>}>
          <p className="mb-4 flex items-center gap-2 text-sm text-muted"><Flag size={15} /> {new Date(stage.eventDate).toLocaleDateString('ru-RU')} · {stage.track}, {stage.city}</p>
          {!stage.results.length ? <p className="text-sm text-muted">Итоговый протокол не добавлен.</p> : <div className="overflow-auto"><table className="w-full text-sm"><thead><tr className="text-left text-muted"><th className="p-2">Место</th><th className="p-2">Пилот</th><th className="p-2 text-right">Очки</th></tr></thead><tbody>{stage.results.map((result, index) => <tr key={`${result.place}-${result.driver}`} className="border-t border-[var(--border)]"><td className="p-2 font-bold">{result.place ?? index + 1}</td><td className="p-2">{result.driver}</td><td className="p-2 text-right tabular-nums">{result.points ?? '—'}</td></tr>)}</tbody></table></div>}
        </Card>)}</div>
      </section>)}
    </main>
  </div>;
}
