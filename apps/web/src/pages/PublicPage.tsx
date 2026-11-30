import { useEffect, useMemo, useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import {
  CalendarDays, Flag, LogIn, MapPin, Minus, Plus, Ticket, Trophy, Users, X, Store, ChevronRight, Route, Medal, LayoutDashboard, Undo2,
} from 'lucide-react';
import { api } from '../shared/api/client';
import { useAuth } from '../shared/auth/AuthContext';
import { Badge } from '../shared/ui/Badge';
import { STATUS_LABELS } from '../shared/charts/chartTheme';

interface StageResult { place: number | null; driver: string; city: string | null; qualification: number | null; points: number | null }
interface PublicStage {
  id: string; name: string; eventDate: string; city: string; track: string; status: string; participants: number;
  resultsPublished: boolean; bookable: boolean; ticketsLeft: number | null; results: StageResult[];
}
interface Standing { place: number; driver: string; city: string | null; points: number; starts: number; wins: number; best: number | null }
interface PublicChampionship { id: string; name: string; year: number; standings: Standing[]; stages: PublicStage[] }
interface UpcomingStage { id: string; name: string; championship: string; eventDate: string; status: string; city: string; track: string; participants: number; ticketsLeft: number }
interface PublicData {
  tickets: { capacity: number; prices: Record<string, number> };
  stats: { championships: number; stages: number; published: number; drivers: number; tracks: number };
  upcoming: UpcomingStage[];
  tracks: { id: string; name: string; city: string; lengthM: number | null; surface: string | null; stages: number }[];
  championships: PublicChampionship[];
}
export interface TicketView {
  code: string; fullName: string; phone: string; quantity: number; ticketType: string; price: number; status: string;
  createdAt: string; issuedAt: string | null;
  stage: { id: string; name: string; eventDate: string; championship: string; track: string; city: string };
}

const TYPE_LABELS: Record<string, string> = { STANDARD: 'Трибуна', PADDOCK: 'Трибуна + паддок' };
const BOX_OFFICE = 'Оплата и получение билета — в кассе на месте проведения этапа. Назовите кассиру код брони и номер телефона.';
const date = (value: string, opts: Intl.DateTimeFormatOptions = { day: 'numeric', month: 'long', year: 'numeric' }) =>
  new Date(value).toLocaleDateString('ru-RU', { timeZone: 'UTC', ...opts });
const rub = (n: number) => `${n.toLocaleString('ru-RU')} ₽`;

function formatPhone(input: string) {
  let d = input.replace(/\D/g, '');
  if (d.startsWith('8')) d = `7${d.slice(1)}`;
  if (d && !d.startsWith('7')) d = `7${d}`;
  d = d.slice(0, 11);
  const p = [d.slice(1, 4), d.slice(4, 7), d.slice(7, 9), d.slice(9, 11)];
  if (!d) return '';
  return `+7${p[0] ? ` ${p[0]}` : ''}${p[1] ? ` ${p[1]}` : ''}${p[2] ? `-${p[2]}` : ''}${p[3] ? `-${p[3]}` : ''}`;
}

function useCountdown(target?: string) {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => { const id = setInterval(() => setNow(Date.now()), 1000); return () => clearInterval(id); }, []);
  if (!target) return null;
  const start = new Date(target).getTime() + 9 * 3600_000 - 3 * 3600_000; // 09:00 МСК в день этапа
  const left = Math.max(0, start - now);
  return { days: Math.floor(left / 86400_000), hours: Math.floor(left / 3600_000) % 24, minutes: Math.floor(left / 60_000) % 60, seconds: Math.floor(left / 1000) % 60 };
}

export function TicketCard({ ticket, onRemove, onReturn }: { ticket: TicketView; onRemove?: () => void; onReturn?: () => void }) {
  return <article className="relative overflow-hidden rounded-2xl border border-[var(--border)] bg-surface shadow-card">
    <div className="flex flex-col sm:flex-row">
      <div className="flex-1 space-y-3 p-5">
        <div className="flex items-start justify-between gap-3">
          <div>
            <p className="text-xs uppercase tracking-wider text-muted">{ticket.stage.championship}</p>
            <h3 className="font-display text-lg font-bold leading-tight">{ticket.stage.name}</h3>
          </div>
          <Badge status={ticket.status} />
        </div>
        <p className="flex items-center gap-2 text-sm text-muted"><CalendarDays size={15} /> {date(ticket.stage.eventDate, { weekday: 'long', day: 'numeric', month: 'long' })}</p>
        <p className="flex items-center gap-2 text-sm text-muted"><MapPin size={15} /> {ticket.stage.track}, {ticket.stage.city}</p>
        <dl className="grid grid-cols-3 gap-2 text-sm">
          <div><dt className="text-xs text-muted">Зритель</dt><dd className="font-medium">{ticket.fullName}</dd></div>
          <div><dt className="text-xs text-muted">Билеты</dt><dd className="font-medium">{ticket.quantity} × {TYPE_LABELS[ticket.ticketType] ?? ticket.ticketType}</dd></div>
          <div><dt className="text-xs text-muted">К оплате в кассе</dt><dd className="font-medium">{rub(ticket.price)}</dd></div>
        </dl>
      </div>
      <div className="relative flex flex-col items-center justify-center gap-1 border-t border-dashed border-[var(--border)] bg-brand/10 p-5 text-center sm:w-52 sm:border-l sm:border-t-0">
        <p className="text-xs uppercase tracking-wider text-muted">Код брони</p>
        <p className="font-mono text-2xl font-bold tracking-widest text-brand" data-testid="ticket-code">{ticket.code}</p>
        <p className="text-xs text-muted">{ticket.phone}</p>
      </div>
    </div>
    <p className="flex items-start gap-2 border-t border-[var(--border)] bg-asphalt/60 px-5 py-3 text-xs text-muted">
      <Store size={15} className="mt-0.5 shrink-0 text-brand" />
      {ticket.status === 'ISSUED' ? `Билет выдан в кассе ${ticket.issuedAt ? date(ticket.issuedAt) : ''}. Вернуть оплаченный билет можно в кассе — назовите код брони.`
        : ticket.status === 'CANCELLED' ? 'Бронь отменена, места вернулись в продажу. Оформите новую, если планы изменятся.'
        : ticket.status === 'RETURNED' ? 'Билет возвращён в кассе, деньги выданы.' : BOX_OFFICE}
    </p>
    {onReturn && ticket.status === 'RESERVED' && <div className="flex justify-end border-t border-[var(--border)] px-5 py-2.5">
      <button type="button" onClick={onReturn} className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm text-danger hover:bg-danger/10"><Undo2 size={15} /> Вернуть билеты</button>
    </div>}
    {onRemove && <button type="button" onClick={onRemove} className="absolute right-2 top-2 rounded-full p-1 text-muted opacity-60 hover:bg-asphalt hover:opacity-100 sm:hidden" aria-label="Убрать из списка"><X size={14} /></button>}
  </article>;
}

function ReturnDialog({ ticket, onClose, onDone }: { ticket: TicketView; onClose: () => void; onDone: () => void }) {
  const client = useQueryClient();
  const cancel = useMutation({
    mutationFn: () => api<TicketView>(`/tickets/my/${ticket.code}/cancel`, { method: 'POST', body: '{}' }),
    onSuccess: () => {
      client.invalidateQueries({ queryKey: ['my-tickets'] });
      client.invalidateQueries({ queryKey: ['public-results'] });
      onDone();
    },
  });
  return <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/60 backdrop-blur-sm sm:items-center sm:p-4" role="dialog" aria-modal="true" aria-label="Возврат билетов" onClick={onClose}>
    <form className="w-full max-w-md space-y-4 rounded-t-3xl bg-surface p-6 shadow-card-hover sm:rounded-3xl" onClick={(e) => e.stopPropagation()} onSubmit={(e) => { e.preventDefault(); cancel.mutate(); }}>
      <h2 className="flex items-center gap-2 font-display text-xl font-bold"><Undo2 className="text-danger" /> Вернуть билеты</h2>
      <p className="text-sm text-muted">Бронь <b className="font-mono text-ink">{ticket.code}</b> на «{ticket.stage.name}», {ticket.quantity} × {TYPE_LABELS[ticket.ticketType] ?? ticket.ticketType}. Места вернутся в продажу, восстановить бронь будет нельзя.</p>
      {cancel.isError && <p role="alert" className="rounded-xl bg-danger/15 p-3 text-sm text-danger">{(cancel.error as Error).message}</p>}
      <div className="grid grid-cols-2 gap-2">
        <button type="button" onClick={onClose} className="rounded-xl border border-[var(--border)] py-3 text-sm">Оставить</button>
        <button type="submit" disabled={cancel.isPending} className="rounded-xl bg-danger py-3 text-sm font-medium text-white disabled:opacity-50">{cancel.isPending ? 'Возвращаем…' : 'Вернуть'}</button>
      </div>
    </form>
  </div>;
}

function TicketsLeft({ left, capacity }: { left: number; capacity: number }) {
  const share = left / (capacity || 1);
  const tone = left === 0 ? 'text-danger' : share < 0.2 ? 'text-warning' : 'text-success';
  const bar = left === 0 ? 'bg-danger' : share < 0.2 ? 'bg-warning' : 'bg-success';
  return <div className="space-y-1.5">
    <div className="flex items-baseline justify-between gap-2">
      <span className="text-xs text-muted">Осталось билетов</span>
      <span className={`font-display text-lg font-bold tabular-nums ${tone}`}>{left}<span className="text-xs font-normal text-muted"> из {capacity}</span></span>
    </div>
    <div className="h-1.5 overflow-hidden rounded-full bg-asphalt"><div className={`h-full rounded-full ${bar}`} style={{ width: `${share * 100}%` }} /></div>
  </div>;
}

function BookingModal({ data, stageId, owner, onClose, onBooked }: {
  data: PublicData; stageId: string; owner: { fullName: string; phone?: string | null };
  onClose: () => void; onBooked: (t: TicketView) => void;
}) {
  const [form, setForm] = useState({ stageId, phone: formatPhone(owner.phone ?? ''), quantity: 2, ticketType: 'STANDARD' });
  const [ticket, setTicket] = useState<TicketView | null>(null);
  const client = useQueryClient();
  const stage = data.upcoming.find((s) => s.id === form.stageId);
  const maxQty = stage?.ticketsLeft ?? 0;
  const quantityOk = form.quantity >= 1 && form.quantity <= maxQty;
  const total = (data.tickets.prices[form.ticketType] ?? 0) * form.quantity;
  const setQuantity = (value: number) => setForm((f) => ({ ...f, quantity: Number.isFinite(value) ? Math.round(value) : 1 }));
  const book = useMutation({
    mutationFn: () => api<TicketView>('/tickets/my', { method: 'POST', body: JSON.stringify(form) }),
    onSuccess: (t) => { setTicket(t); onBooked(t); },
    onSettled: () => {
      client.invalidateQueries({ queryKey: ['public-results'] });
      client.invalidateQueries({ queryKey: ['my-tickets'] });
    },
  });
  useEffect(() => {
    if (maxQty > 0 && form.quantity > maxQty) setForm((f) => ({ ...f, quantity: maxQty }));
  }, [maxQty, form.quantity]);
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose(); };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);
  const phoneOk = form.phone.replace(/\D/g, '').length === 11;

  return <div className="fixed inset-0 z-50 flex items-end justify-center bg-black/60 p-0 backdrop-blur-sm sm:items-center sm:p-4" role="dialog" aria-modal="true" aria-label="Бронь билета" onClick={onClose}>
    <div className="max-h-[94vh] w-full max-w-xl overflow-y-auto rounded-t-3xl bg-surface p-5 shadow-card-hover sm:rounded-3xl sm:p-7" onClick={(e) => e.stopPropagation()}>
      <div className="mb-4 flex items-center justify-between">
        <h2 className="flex items-center gap-2 font-display text-xl font-bold"><Ticket className="text-brand" /> {ticket ? 'Ваш билет' : 'Бронь билета'}</h2>
        <button type="button" onClick={onClose} className="rounded-full p-2 text-muted hover:bg-asphalt" aria-label="Закрыть"><X size={18} /></button>
      </div>
      {ticket ? <div className="space-y-4">
        <p className="rounded-xl bg-success/15 p-3 text-sm text-success">Бронь оформлена и привязана к вашему аккаунту. Код понадобится в кассе.</p>
        <TicketCard ticket={ticket} />
        <button type="button" className="w-full rounded-xl bg-brand py-3 font-medium text-white hover:brightness-110" onClick={onClose}>Готово</button>
      </div> : <form className="space-y-4" onSubmit={(e) => { e.preventDefault(); book.mutate(); }}>
        <label className="block space-y-1.5 text-sm"><span className="text-muted">Этап</span>
          <select className="input-field" value={form.stageId} onChange={(e) => setForm({ ...form, stageId: e.target.value })}>
            {data.upcoming.map((s) => <option key={s.id} value={s.id} disabled={s.ticketsLeft === 0}>{s.name} · {date(s.eventDate, { day: 'numeric', month: 'long' })}{s.ticketsLeft === 0 ? ' (мест нет)' : ''}</option>)}
          </select>
        </label>
        {stage && <div className="space-y-2 rounded-xl border border-[var(--border)] p-3">
          <p className="flex items-center gap-2 text-xs text-muted"><MapPin size={14} /> {stage.track}, {stage.city}</p>
          <TicketsLeft left={stage.ticketsLeft} capacity={data.tickets.capacity} />
        </div>}
        <div className="rounded-xl border border-[var(--border)] p-3 text-sm">
          <p className="text-xs text-muted">Аккаунт</p>
          <p className="font-medium">{owner.fullName}</p>
          <p className="text-xs text-muted">Бронь будет привязана к этому аккаунту</p>
        </div>
        <label className="block space-y-1.5 text-sm"><span className="text-muted">Телефон для кассы</span>
          <input className="input-field" required inputMode="tel" autoComplete="tel" placeholder="+7 900 123-45-67" value={form.phone} onChange={(e) => setForm({ ...form, phone: formatPhone(e.target.value) })} />
        </label>
        <div className="grid grid-cols-2 gap-2">
          {Object.entries(data.tickets.prices).map(([type, price]) => <button key={type} type="button" onClick={() => setForm({ ...form, ticketType: type })}
            className={`rounded-xl border p-3 text-left text-sm transition ${form.ticketType === type ? 'border-brand bg-brand/10' : 'border-[var(--border)] hover:border-brand/50'}`}>
            <span className="block font-medium">{TYPE_LABELS[type] ?? type}</span><span className="text-muted">{rub(price)}</span>
          </button>)}
        </div>
        <div className="space-y-2 rounded-xl bg-asphalt/70 p-3">
          <div className="flex items-center justify-between gap-3">
            <span className="text-sm text-muted">Количество</span>
            <div className="flex items-center gap-2">
              <button type="button" className="rounded-lg border border-[var(--border)] p-1.5 disabled:opacity-40" disabled={form.quantity <= 1} onClick={() => setQuantity(form.quantity - 1)} aria-label="Меньше"><Minus size={16} /></button>
              <input type="number" inputMode="numeric" min={1} max={maxQty} value={form.quantity} aria-label="Количество билетов"
                onChange={(e) => setQuantity(e.target.valueAsNumber)}
                className="w-16 rounded-lg border border-[var(--border)] bg-surface py-1 text-center font-bold tabular-nums outline-none focus:border-brand" />
              <button type="button" className="rounded-lg border border-[var(--border)] p-1.5 disabled:opacity-40" disabled={form.quantity >= maxQty} onClick={() => setQuantity(form.quantity + 1)} aria-label="Больше"><Plus size={16} /></button>
              <button type="button" className="rounded-lg px-2 py-1 text-xs text-brand hover:bg-brand/10 disabled:opacity-40" disabled={!maxQty || form.quantity === maxQty} onClick={() => setQuantity(maxQty)}>Все {maxQty}</button>
            </div>
          </div>
          <p className={`text-xs ${quantityOk ? 'text-muted' : 'text-danger'}`}>
            {maxQty === 0 ? 'Билеты на этот этап закончились' : quantityOk ? `Можно забронировать от 1 до ${maxQty} — сколько осталось на этап` : `Доступно от 1 до ${maxQty} билетов`}
          </p>
        </div>
        <div className="flex items-center justify-between text-sm"><span className="text-muted">К оплате в кассе</span><span className="font-display text-xl font-bold">{rub(total)}</span></div>
        <p className="flex items-start gap-2 text-xs text-muted"><Store size={14} className="mt-0.5 shrink-0" /> Онлайн-оплаты нет: бронь бесплатна, билет оплачивается и выдаётся в кассе.</p>
        {book.isError && <p role="alert" className="rounded-xl bg-danger/15 p-3 text-sm text-danger">{(book.error as Error).message}</p>}
        <button type="submit" disabled={book.isPending || !phoneOk || owner.fullName.trim().length < 2 || !stage || !quantityOk}
          className="btn-glow w-full rounded-xl bg-brand py-3.5 font-medium text-white disabled:opacity-50">{book.isPending ? 'Оформляем…' : 'Забронировать'}</button>
      </form>}
    </div>
  </div>;
}

export function PublicPage() {
  const { user, hasPermission } = useAuth();
  const location = useLocation();
  const navigate = useNavigate();
  const canBook = !!user && hasPermission('ticket.book_own');
  const { data, isLoading, isError, refetch } = useQuery({ queryKey: ['public-results'], queryFn: () => api<PublicData>('/public'), refetchInterval: 60_000 });
  const mine = useQuery({
    queryKey: ['my-tickets', user?.id], enabled: canBook,
    queryFn: () => api<{ items: TicketView[] }>('/tickets/my'),
  });
  const [booking, setBooking] = useState<string | null>(null);
  const [returning, setReturning] = useState<TicketView | null>(null);
  const [champId, setChampId] = useState<string>();
  const [stageId, setStageId] = useState<string>();
  const goHome = () => {
    setBooking(null);
    setReturning(null);
    setChampId(undefined);
    setStageId(undefined);
    void refetch();
    if (canBook) void mine.refetch();
    window.scrollTo({ top: 0, behavior: 'smooth' });
    if (location.pathname !== '/public' || location.search || location.hash) navigate('/public', { replace: true });
  };
  const openBooking = (stageId: string) => {
    if (!user) { window.location.assign(`/login?next=${encodeURIComponent(`/public#tickets`)}&book=${stageId}`); return; }
    if (!canBook) return;
    setBooking(stageId);
  };
  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const book = params.get('book');
    if (book && canBook) { setBooking(book); params.delete('book'); const url = `${window.location.pathname}${params.toString() ? `?${params}` : ''}${window.location.hash}`; window.history.replaceState({}, '', url); }
  }, [canBook]);

  const next = data?.upcoming[0];
  const countdown = useCountdown(next?.eventDate);
  const withResults = useMemo(() => data?.championships.filter((c) => c.stages.some((s) => s.resultsPublished)) ?? [], [data]);
  const champ = withResults.find((c) => c.id === champId) ?? withResults[0];
  const publishedStages = champ?.stages.filter((s) => s.resultsPublished) ?? [];
  const stage = publishedStages.find((s) => s.id === stageId) ?? publishedStages[0];
  const calendar = useMemo(() => (data?.championships ?? []).flatMap((c) => c.stages.map((s) => ({ ...s, championship: c.name })))
    .sort((a, b) => new Date(b.eventDate).getTime() - new Date(a.eventDate).getTime()), [data]);

  const nav = [['#calendar', 'Календарь'], ['#results', 'Результаты'], ['#standings', 'Зачёт'], ['#tracks', 'Трассы'], ['#tickets', 'Мои билеты']];

  return <div className="min-h-screen bg-asphalt text-ink">
    <header className="sticky top-0 z-40 border-b border-[var(--border)] bg-surface/85 backdrop-blur">
      <div className="mx-auto flex max-w-6xl items-center gap-4 px-4 py-3 md:px-8">
        <Link to="/public" onClick={(e) => { e.preventDefault(); goHome(); }} className="font-display text-xl font-bold"><span className="text-brand">Drift</span>Control</Link>
        <nav className="hidden flex-1 items-center gap-1 text-sm md:flex">
          {nav.map(([href, label]) => <a key={href} href={href} className="rounded-lg px-3 py-2 text-muted hover:bg-asphalt hover:text-ink">{label}{href === '#tickets' && (mine.data?.items.length ?? 0) > 0 && <span className="ml-1 rounded-full bg-brand px-1.5 text-xs text-white">{mine.data?.items.length}</span>}</a>)}
        </nav>
        <div className="ml-auto flex items-center gap-2">
          {next && <button type="button" onClick={() => openBooking(next.id)} className="hidden items-center gap-2 rounded-xl border border-brand/40 px-3 py-2 text-sm text-brand hover:bg-brand/10 sm:inline-flex"><Ticket size={16} /> Билеты</button>}
          {user
            ? <Link to="/" className="inline-flex items-center gap-2 rounded-xl bg-brand px-4 py-2 text-sm font-medium text-white hover:brightness-110"><LayoutDashboard size={16} /> Кабинет</Link>
            : <Link to="/login" className="inline-flex items-center gap-2 rounded-xl bg-brand px-4 py-2 text-sm font-medium text-white hover:brightness-110"><LogIn size={16} /> Войти</Link>}
        </div>
      </div>
      <nav className="flex gap-1 overflow-x-auto px-3 pb-2 text-sm md:hidden">
        {nav.map(([href, label]) => <a key={href} href={href} className="shrink-0 rounded-lg bg-asphalt px-3 py-1.5 text-muted">{label}{href === '#tickets' && (mine.data?.items.length ?? 0) > 0 ? ` · ${mine.data?.items.length}` : ''}</a>)}
      </nav>
    </header>

    <main className="mx-auto max-w-6xl space-y-14 px-4 py-8 md:px-8 md:py-12">
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-[#1C1F24] via-[#2a1512] to-[#E23E2C] p-6 text-white shadow-card md:p-10">
        <div className="pointer-events-none absolute -right-20 -top-20 h-72 w-72 rounded-full bg-white/10 blur-3xl" />
        <div className="relative grid gap-8 lg:grid-cols-[1.3fr_1fr] lg:items-center">
          <div className="space-y-5">
            <p className="inline-flex items-center gap-2 rounded-full bg-white/10 px-3 py-1 text-xs uppercase tracking-wider"><span className="h-2 w-2 animate-pulse rounded-full bg-[#4ade80]" /> Сезон {new Date().getFullYear()} в самом разгаре</p>
            <h1 className="font-display text-3xl font-bold leading-tight md:text-5xl">Дрифт вживую: календарь, результаты и билеты</h1>
            <p className="max-w-xl text-white/75">Смотрите расписание и итоги без регистрации. Чтобы забронировать билет, войдите в аккаунт — бронь привяжется к нему; оплата и выдача в кассе у трассы.</p>
            <div className="flex flex-wrap gap-3">
              {next && <button type="button" onClick={() => openBooking(next.id)} className="btn-glow inline-flex items-center gap-2 rounded-xl bg-white px-5 py-3 font-medium text-[#E23E2C]"><Ticket size={18} /> {user ? 'Забронировать билет' : 'Войти и забронировать'}</button>}
              <a href="#results" className="inline-flex items-center gap-2 rounded-xl border border-white/30 px-5 py-3 font-medium hover:bg-white/10"><Trophy size={18} /> Результаты</a>
            </div>
          </div>
          {next ? <div className="rounded-2xl bg-black/30 p-5 backdrop-blur">
            <p className="text-xs uppercase tracking-wider text-white/60">Ближайший этап · {next.championship}</p>
            <h2 className="mt-1 font-display text-2xl font-bold">{next.name}</h2>
            <p className="mt-1 flex items-center gap-2 text-sm text-white/75"><MapPin size={15} /> {next.track}, {next.city} · {date(next.eventDate, { day: 'numeric', month: 'long' })}</p>
            {countdown && <div className="mt-4 grid grid-cols-4 gap-2 text-center">
              {[['дн', countdown.days], ['ч', countdown.hours], ['мин', countdown.minutes], ['сек', countdown.seconds]].map(([l, v]) =>
                <div key={l} className="rounded-xl bg-white/10 py-2"><p className="font-display text-2xl font-bold tabular-nums">{String(v).padStart(2, '0')}</p><p className="text-xs text-white/60">{l}</p></div>)}
            </div>}
            <div className="mt-4 space-y-1 text-xs text-white/70">
              <div className="flex items-baseline justify-between"><span>Осталось билетов</span><span><b className="font-display text-lg text-white">{next.ticketsLeft}</b> из {data?.tickets.capacity}</span></div>
              <div className="h-1.5 overflow-hidden rounded-full bg-white/15"><div className="h-full rounded-full bg-white" style={{ width: `${(next.ticketsLeft / (data?.tickets.capacity || 1)) * 100}%` }} /></div>
            </div>
          </div> : !isLoading && <div className="rounded-2xl bg-black/30 p-5 text-white/75">Новые этапы скоро появятся в календаре.</div>}
        </div>
      </section>

      {isLoading && <p className="text-muted">Загружаем календарь…</p>}
      {isError && <p role="alert" className="text-danger">Публичные данные временно недоступны. Попробуйте обновить страницу.</p>}

      {data && <>
        <section className="grid grid-cols-2 gap-3 md:grid-cols-5">
          {[['Чемпионатов', data.stats.championships, Trophy], ['Этапов в календаре', data.stats.stages, Flag], ['С итогами', data.stats.published, Medal], ['Пилотов', data.stats.drivers, Users], ['Трасс', data.stats.tracks, Route]].map(([label, value, Icon]) => {
            const I = Icon as typeof Trophy;
            return <div key={label as string} className="glass-card p-4"><I size={18} className="text-brand" /><p className="mt-2 font-display text-2xl font-bold">{value as number}</p><p className="text-xs text-muted">{label as string}</p></div>;
          })}
        </section>

        <section className="grid gap-3 md:grid-cols-3">
          {[[LogIn, 'Войдите в аккаунт', 'Бронь доступна только после входа и сразу привязывается к вашему профилю.'], [Ticket, 'Выберите этап и число билетов', 'Количество не больше остатка на этап; код брони появится сразу.'], [Store, 'Оплатите в кассе', 'Назовите код кассиру у трассы и получите билет.']].map(([Icon, title, text], i) => {
            const I = Icon as typeof Ticket;
            return <div key={i} className="flex gap-4 rounded-2xl border border-[var(--border)] bg-surface p-5">
              <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-brand/15 text-brand"><I size={20} /></div>
              <div><p className="font-medium">{i + 1}. {title as string}</p><p className="text-sm text-muted">{text as string}</p></div>
            </div>;
          })}
        </section>

        <section id="calendar" className="scroll-mt-28 space-y-4">
          <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><CalendarDays className="text-brand" /> Календарь этапов</h2>
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            {calendar.map((s) => <article key={s.id} className="glass-card flex flex-col gap-3 p-5">
              <div className="flex items-start gap-4">
                <div className="flex w-14 shrink-0 flex-col items-center rounded-xl bg-brand/15 py-2 text-brand">
                  <span className="font-display text-xl font-bold leading-none">{date(s.eventDate, { day: 'numeric' })}</span>
                  <span className="text-xs">{date(s.eventDate, { month: 'short' })}</span>
                </div>
                <div className="min-w-0">
                  <p className="truncate text-xs text-muted">{s.championship}</p>
                  <h3 className="font-medium leading-snug">{s.name}</h3>
                  <p className="text-xs text-muted">{s.track}, {s.city}</p>
                </div>
              </div>
              <div className="mt-auto flex flex-wrap items-center gap-2">
                <Badge status={s.status} />
                <span className="text-xs text-muted">допущено пилотов: {s.participants}</span>
              </div>
              {s.bookable && s.ticketsLeft !== null && <TicketsLeft left={s.ticketsLeft} capacity={data.tickets.capacity} />}
              {s.bookable ? <button type="button" onClick={() => openBooking(s.id)} disabled={s.ticketsLeft === 0}
                className="inline-flex items-center justify-center gap-2 rounded-xl bg-brand py-2.5 text-sm font-medium text-white hover:brightness-110 disabled:opacity-50">
                <Ticket size={16} /> {s.ticketsLeft === 0 ? 'Билеты закончились' : user ? 'Забронировать билеты' : 'Войти и забронировать'}
              </button> : s.resultsPublished ? <button type="button" onClick={() => { const c = data.championships.find((x) => x.stages.some((y) => y.id === s.id)); setChampId(c?.id); setStageId(s.id); document.getElementById('results')?.scrollIntoView({ behavior: 'smooth' }); }}
                className="inline-flex items-center justify-center gap-1 rounded-xl border border-[var(--border)] py-2.5 text-sm hover:border-brand/50 hover:text-brand">Смотреть итоги <ChevronRight size={16} /></button>
                : <p className="rounded-xl bg-asphalt py-2.5 text-center text-xs text-muted">Итоги появятся после публикации</p>}
            </article>)}
          </div>
        </section>

        <section id="results" className="scroll-mt-28 space-y-4">
          <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><Trophy className="text-brand" /> Результаты этапов</h2>
          {champ ? <>
            <div className="flex flex-wrap gap-2">
              {withResults.map((c) => <button key={c.id} type="button" onClick={() => { setChampId(c.id); setStageId(undefined); }}
                className={`rounded-xl px-4 py-2 text-sm ${c.id === champ.id ? 'bg-brand text-white' : 'border border-[var(--border)] bg-surface hover:border-brand/50'}`}>{c.name}</button>)}
            </div>
            <div className="flex gap-2 overflow-x-auto pb-1">
              {publishedStages.map((s) => <button key={s.id} type="button" onClick={() => setStageId(s.id)}
                className={`shrink-0 rounded-lg px-3 py-1.5 text-sm ${s.id === stage?.id ? 'bg-ink text-surface' : 'bg-surface text-muted hover:text-ink'}`}>{s.name}</button>)}
            </div>
            {stage && <div className="space-y-4">
              <div className="grid gap-3 sm:grid-cols-3">
                {stage.results.slice(0, 3).map((r, i) => <div key={r.driver} className={`rounded-2xl p-4 ${['bg-[#f5c542]/20', 'bg-[#c0c6cf]/25', 'bg-[#cd7f32]/20'][i]}`}>
                  <p className="font-display text-3xl font-bold">{['🥇', '🥈', '🥉'][i]} {r.place}</p>
                  <p className="mt-1 font-medium">{r.driver}</p>
                  <p className="text-xs text-muted">{r.city ?? '—'} · {r.points ?? 0} очков · квалификация {r.qualification ?? '—'}</p>
                </div>)}
              </div>
              <div className="overflow-hidden rounded-2xl border border-[var(--border)] bg-surface">
                <table className="w-full text-sm">
                  <thead><tr className="bg-asphalt/60 text-left text-muted"><th className="p-3">Место</th><th className="p-3">Пилот</th><th className="p-3">Город</th><th className="p-3 text-right">Квалификация</th><th className="p-3 text-right">Очки</th></tr></thead>
                  <tbody>{stage.results.slice(3).map((r, i) => <tr key={`${r.place}-${r.driver}`} className="border-t border-[var(--border)]">
                    <td className="p-3 font-bold">{r.place ?? i + 4}</td><td className="p-3">{r.driver}</td><td className="p-3 text-muted">{r.city ?? '—'}</td>
                    <td className="p-3 text-right tabular-nums">{r.qualification ?? '—'}</td><td className="p-3 text-right tabular-nums">{r.points ?? '—'}</td></tr>)}</tbody>
                </table>
              </div>
            </div>}
          </> : <p className="text-muted">Итоги пока не опубликованы.</p>}
        </section>

        <section id="standings" className="scroll-mt-28 space-y-4">
          <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><Medal className="text-brand" /> Общий зачёт {champ ? `· ${champ.name}` : ''}</h2>
          {champ?.standings.length ? <div className="overflow-hidden rounded-2xl border border-[var(--border)] bg-surface">
            <table className="w-full text-sm">
              <thead><tr className="bg-asphalt/60 text-left text-muted"><th className="p-3">#</th><th className="p-3">Пилот</th><th className="p-3">Город</th><th className="p-3 text-right">Старты</th><th className="p-3 text-right">Победы</th><th className="p-3 text-right">Очки</th></tr></thead>
              <tbody>{champ.standings.map((r) => <tr key={r.driver} className="border-t border-[var(--border)]">
                <td className="p-3 font-bold">{r.place}</td><td className="p-3 font-medium">{r.driver}</td><td className="p-3 text-muted">{r.city ?? '—'}</td>
                <td className="p-3 text-right tabular-nums">{r.starts}</td><td className="p-3 text-right tabular-nums">{r.wins}</td>
                <td className="p-3 text-right">
                  <div className="flex items-center justify-end gap-2"><div className="hidden h-1.5 w-24 overflow-hidden rounded-full bg-asphalt sm:block"><div className="h-full bg-brand" style={{ width: `${(r.points / (champ.standings[0].points || 1)) * 100}%` }} /></div><span className="font-bold tabular-nums">{r.points}</span></div>
                </td></tr>)}</tbody>
            </table>
          </div> : <p className="text-muted">Зачёт сформируется после публикации итогов.</p>}
        </section>

        <section id="tracks" className="scroll-mt-28 space-y-4">
          <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><Route className="text-brand" /> Трассы сезона</h2>
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            {data.tracks.map((t) => <div key={t.id} className="rounded-2xl border border-[var(--border)] bg-surface p-4">
              <p className="font-medium">{t.name}</p>
              <p className="flex items-center gap-1 text-xs text-muted"><MapPin size={12} /> {t.city}</p>
              <p className="mt-2 text-xs text-muted">{t.lengthM ? `${t.lengthM} м` : '—'} · {t.surface ?? 'покрытие уточняется'} · этапов: {t.stages}</p>
            </div>)}
          </div>
        </section>
      </>}

      <section id="tickets" className="scroll-mt-28 space-y-4">
        <h2 className="flex items-center gap-2 font-display text-2xl font-bold"><Ticket className="text-brand" /> Мои билеты</h2>
        {!user ? <div className="rounded-2xl border border-dashed border-[var(--border)] p-6 text-center space-y-3">
          <p className="text-sm text-muted">Брони привязаны к аккаунту. Войдите, чтобы купить билет или увидеть свои брони.</p>
          <div className="flex flex-wrap justify-center gap-2">
            <Link to="/login" className="inline-flex items-center gap-2 rounded-xl bg-brand px-4 py-2 text-sm font-medium text-white"><LogIn size={16} /> Войти</Link>
            <Link to="/register" className="inline-flex items-center gap-2 rounded-xl border border-[var(--border)] px-4 py-2 text-sm">Зарегистрироваться</Link>
          </div>
        </div> : !canBook ? <p className="rounded-2xl border border-dashed border-[var(--border)] p-6 text-center text-sm text-muted">У вашей роли нет права бронировать билеты зрителя.</p>
          : mine.isLoading ? <p className="text-muted">Загружаем ваши брони…</p>
          : mine.isError ? <p role="alert" className="text-danger">Не удалось загрузить билеты аккаунта.</p>
          : !(mine.data?.items.length) ? <p className="rounded-2xl border border-dashed border-[var(--border)] p-6 text-center text-sm text-muted">У аккаунта пока нет броней. Выберите этап в календаре и нажмите «Забронировать».</p>
          : <div className="grid gap-4 lg:grid-cols-2">{mine.data.items.map((t) =>
            <TicketCard key={t.code} ticket={t} onReturn={t.status === 'RESERVED' ? () => setReturning(t) : undefined} />)}</div>}
      </section>
    </main>

    <footer className="border-t border-[var(--border)] bg-surface">
      <div className="mx-auto grid max-w-6xl gap-6 px-4 py-8 text-sm text-muted md:grid-cols-3 md:px-8">
        <div><p className="font-display text-lg font-bold text-ink"><span className="text-brand">Drift</span>Control</p><p>Информационная система соревнований по дрифту.</p></div>
        <div><p className="font-medium text-ink">Касса</p><p>Открывается в день этапа в 08:00 у главного въезда. {STATUS_LABELS.RESERVED} — значит бронь ждёт оплаты.</p></div>
        <div><p className="font-medium text-ink">Участникам</p><p>Пилоты и зрители работают в <Link to="/login" className="text-brand hover:underline">личном кабинете</Link>. Новый аккаунт — на странице <Link to="/register" className="text-brand hover:underline">регистрации</Link>.</p></div>
      </div>
    </footer>

    {booking && data && user && <BookingModal data={data} stageId={booking} owner={user} onClose={() => setBooking(null)} onBooked={() => undefined} />}
    {returning && <ReturnDialog ticket={returning} onClose={() => setReturning(null)} onDone={() => setReturning(null)} />}
  </div>;
}
