import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Search, X } from 'lucide-react';
import { api } from '../api/client';
import { useAuth } from '../auth/AuthContext';
import { Button } from '../ui/Button';
import { applicationReadPermissions, stageReadPermissions } from '@driftcontrol/shared';

interface SearchResult { kind: string; title: string; description: string; href: string }

export function GlobalShortcuts() {
  const navigate = useNavigate();
  const { hasPermission } = useAuth();
  const [dialog, setDialog] = useState<'search' | 'help' | null>(null);
  const [query, setQuery] = useState('');
  const [debounced, setDebounced] = useState('');
  const canReadStages = stageReadPermissions.some(hasPermission);
  const canReadApplications = applicationReadPermissions.some(hasPermission);
  const canSearch = canReadStages || canReadApplications || hasPermission('championship.read');
  const shortcuts = useMemo(() => [
    ...(canSearch ? [{ key: 'Ctrl+K', label: 'Поиск по доступным разделам и данным' }] : []),
    { key: '?', label: 'Справка по сочетаниям клавиш' },
    { key: 'Alt+1', label: 'Дашборд', href: '/' },
    ...(canReadStages || hasPermission('championship.read') ? [{ key: 'Alt+2', label: 'Чемпионаты', href: '/championships' }] : []),
    ...(canReadStages ? [{ key: 'Alt+3', label: 'Этапы', href: '/stages' }] : []),
    ...(canReadApplications ? [{ key: 'Alt+4', label: 'Заявки', href: '/applications' }] : []),
    { key: 'Alt+5', label: 'Личный кабинет', href: '/me' },
    ...(hasPermission('dba.health.read') ? [{ key: 'Alt+6', label: 'Здоровье БД', href: '/dba' }] : []),
    ...(['audit.read', 'dba.audit.read'].some(hasPermission) ? [{ key: 'Alt+7', label: 'Журнал аудита', href: '/audit' }] : []),
    ...(hasPermission('dba.backup.manage') ? [{ key: 'Alt+8', label: 'Резервные копии', href: '/dba/backups' }] : []),
  ], [hasPermission, canSearch, canReadStages, canReadApplications]);

  useEffect(() => {
    const timer = window.setTimeout(() => setDebounced(query.trim()), 180);
    return () => window.clearTimeout(timer);
  }, [query]);

  const results = useQuery({
    queryKey: ['global-search', debounced],
    queryFn: () => api<{ items: SearchResult[] }>(`/search?q=${encodeURIComponent(debounced)}`),
    enabled: canSearch && dialog === 'search' && debounced.length >= 2,
  });

  useEffect(() => {
    const handler = (event: KeyboardEvent) => {
      const target = event.target as HTMLElement | null;
      const typing = Boolean(target && (target.isContentEditable || ['INPUT', 'TEXTAREA', 'SELECT'].includes(target.tagName)));
      if (canSearch && (event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault(); setDialog('search'); return;
      }
      if (event.key === '?' && !typing) { event.preventDefault(); setDialog('help'); return; }
      if (typing || !event.altKey) return;
      const item = shortcuts.find((s) => s.key === `Alt+${event.key}` && 'href' in s);
      if (item && 'href' in item && item.href) { event.preventDefault(); navigate(item.href); setDialog(null); }
    };
    window.addEventListener('keydown', handler);
    return () => window.removeEventListener('keydown', handler);
  }, [navigate, shortcuts, canSearch]);

  if (!dialog) return null;
  return <div className="fixed inset-0 z-[80] flex items-start justify-center bg-black/60 p-4 pt-[12vh] backdrop-blur-sm" onMouseDown={(e) => { if (e.target === e.currentTarget) setDialog(null); }}>
    <section role="dialog" aria-modal="true" aria-label={dialog === 'search' ? 'Быстрый поиск' : 'Сочетания клавиш'} className="glass-card w-full max-w-2xl overflow-hidden p-4 shadow-2xl">
      <div className="mb-3 flex items-center justify-between">
        <h2 className="font-display text-lg font-bold">{dialog === 'search' ? 'Быстрый поиск' : 'Сочетания клавиш'}</h2>
        <button aria-label="Закрыть" onClick={() => setDialog(null)} className="rounded-lg p-2 text-muted hover:text-ink"><X size={18} /></button>
      </div>
      {dialog === 'search' ? <>
        <div className="flex items-center gap-3 rounded-xl border border-[var(--border)] bg-asphalt px-3">
          <Search size={18} className="text-muted" />
          <input autoFocus value={query} onChange={(e) => setQuery(e.target.value)} onKeyDown={(e) => { if (e.key === 'Escape') setDialog(null); }} placeholder="Название этапа, чемпионата, пилота или номер заявки" className="h-12 w-full bg-transparent outline-none" />
          <kbd className="rounded bg-surface px-2 py-1 text-xs text-muted">Esc</kbd>
        </div>
        <div className="max-h-[55vh] overflow-auto pt-2">
          {debounced.length < 2 ? <p className="p-4 text-sm text-muted">Введите не менее двух символов. Результаты ограничены вашими правами.</p> : results.isLoading ? <p className="p-4 text-sm text-muted">Поиск…</p> : results.isError ? <p role="alert" className="p-4 text-sm text-danger">Поиск временно недоступен.</p> : results.data?.items.length ? results.data.items.map((item, index) => <button key={`${item.kind}:${item.href}:${index}`} onClick={() => { navigate(item.href); setDialog(null); }} className="flex w-full items-start gap-3 rounded-lg p-3 text-left hover:bg-asphalt"><span className="mt-0.5 min-w-20 text-xs uppercase tracking-wide text-brand">{item.kind}</span><span><strong className="block text-sm">{item.title}</strong><span className="text-xs text-muted">{item.description}</span></span></button>) : <p className="p-4 text-sm text-muted">Совпадений нет.</p>}
        </div>
      </> : <div className="space-y-2">{shortcuts.map((shortcut) => <div key={shortcut.key} className="flex items-center justify-between gap-4 rounded-lg bg-asphalt p-3 text-sm"><span>{shortcut.label}</span><kbd className="rounded bg-surface px-2 py-1 font-mono text-xs text-muted">{shortcut.key}</kbd></div>)}<Button variant="secondary" className="mt-2" onClick={() => setDialog(null)}>Закрыть</Button></div>}
    </section>
  </div>;
}
