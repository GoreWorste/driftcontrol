import { Link, useLocation, Outlet } from 'react-router-dom';
import {
  LayoutDashboard, Trophy, Flag, FileText, Database, LogOut, Menu, X,
  Activity, HardDrive, Wrench, Gauge, Shield, AlertTriangle, UserCircle, Users, BookOpen, Ticket, Globe,
} from 'lucide-react';
import { useState, useMemo } from 'react';
import { useAuth } from '../auth/AuthContext';
import { Button } from '../ui/Button';
import { GlobalShortcuts } from './GlobalShortcuts';
import { SystemDbStatus } from './SystemDbStatus';
import { applicationReadPermissions, stageReadPermissions } from '@driftcontrol/shared';

interface NavItem { to: string; label: string; icon: React.ReactNode; permission?: string | readonly string[] }

const coreNav: NavItem[] = [
  { to: '/', label: 'Дашборд', icon: <LayoutDashboard size={20} /> },
  { to: '/me', label: 'Личный кабинет', icon: <UserCircle size={20} /> },
];

const businessNav: NavItem[] = [
  { to: '/championships', label: 'Чемпионаты', icon: <Trophy size={20} />, permission: ['championship.read', ...stageReadPermissions] },
  { to: '/stages', label: 'Этапы', icon: <Flag size={20} />, permission: stageReadPermissions },
  { to: '/applications', label: 'Заявки', icon: <FileText size={20} />, permission: applicationReadPermissions },
  { to: '/teams', label: 'Команды и тренеры', icon: <Users size={20} />, permission: 'team.read' },
  { to: '/dictionaries', label: 'Справочники', icon: <BookOpen size={20} />, permission: 'dictionary.manage' },
  { to: '/tickets', label: 'Билеты (касса)', icon: <Ticket size={20} />, permission: 'ticket.manage' },
  { to: '/audit', label: 'Журнал аудита', icon: <Shield size={20} />, permission: 'audit.read' },
  { to: '/public', label: 'Публичный сайт', icon: <Globe size={20} /> },
];

const dbaNav: NavItem[] = [
  { to: '/dba', label: 'Здоровье БД', icon: <Activity size={20} />, permission: 'dba.health.read' },
  { to: '/dba/backups', label: 'Резервные копии', icon: <HardDrive size={20} />, permission: 'dba.backup.manage' },
  { to: '/dba/maintenance', label: 'Обслуживание', icon: <Wrench size={20} />, permission: 'dba.maintenance.manage' },
  { to: '/dba/performance', label: 'Производительность', icon: <Gauge size={20} />, permission: 'dba.performance.read' },
  { to: '/dba/privileges', label: 'Роли и привилегии', icon: <Shield size={20} />, permission: 'dba.privileges.read' },
  { to: '/dba/emergency', label: 'Аварийный доступ', icon: <AlertTriangle size={20} />, permission: 'dba.breakglass.manage' },
  { to: '/audit', label: 'Технический аудит', icon: <Shield size={20} />, permission: 'dba.audit.read' },
];

function filterByPermission(items: NavItem[], hasPermission: (p: string) => boolean) {
  return items.filter(({ permission }) => permission === undefined ||
    (typeof permission === 'string' ? hasPermission(permission) : permission.some(hasPermission)));
}

/** Один активный пункт: самый длинный совпавший path (иначе /dba светится на /dba/emergency). */
function navPathMatches(pathname: string, to: string): boolean {
  if (to === '/') return pathname === '/';
  return pathname === to || pathname.startsWith(`${to}/`);
}

function resolveActiveNavTo(pathname: string, items: NavItem[]): string | undefined {
  let best: string | undefined;
  let bestLen = -1;
  for (const { to } of items) {
    if (!navPathMatches(pathname, to)) continue;
    if (to.length > bestLen) {
      best = to;
      bestLen = to.length;
    }
  }
  return best;
}

export function Layout() {
  const { user, logout, hasPermission, primaryRoleLabel } = useAuth();
  const location = useLocation();
  const [sidebarOpen, setSidebarOpen] = useState(false);

  const isDbaRoute = location.pathname.startsWith('/dba');
  const isDbaOperatorPanel = isDbaRoute && hasPermission('dba.health.read');

  const filteredNav = useMemo(() => {
    const items = [...coreNav];
    const business = filterByPermission(businessNav, hasPermission);
    const dba = filterByPermission(dbaNav, hasPermission);

    if (isDbaOperatorPanel) {
      items.push(...dba);
    } else {
      items.push(...business);
      if (dba.length) items.push(...dba);
    }
    return items;
  }, [isDbaOperatorPanel, hasPermission]);

  const activeNavTo = useMemo(
    () => resolveActiveNavTo(location.pathname, filteredNav),
    [location.pathname, filteredNav],
  );

  const pageTitle = location.pathname.startsWith('/me')
    ? 'Личный кабинет'
    : filteredNav.find((n) => n.to === activeNavTo)?.label || 'DriftControl';

  return (
    <div className="min-h-screen flex relative">
      <GlobalShortcuts />
      <div className="fixed inset-0 pointer-events-none">
        <div className="absolute top-0 right-0 w-[500px] h-[500px] rounded-full opacity-[0.07] blur-3xl" style={{ background: 'var(--brand)' }} />
        <div className="absolute bottom-0 left-64 w-[400px] h-[400px] rounded-full opacity-[0.04] blur-3xl" style={{ background: 'var(--brand)' }} />
      </div>

      <aside className={`fixed inset-y-0 left-0 z-40 flex w-64 flex-col glass border-r border-[var(--border)] transform transition-all duration-500 ease-spring lg:translate-x-0 lg:sticky lg:top-0 lg:h-screen ${sidebarOpen ? 'translate-x-0 shadow-glow' : '-translate-x-full'}`}>
        <div className="shrink-0 p-6 border-b border-[var(--border)]">
          <Link to="/" className="font-display text-xl font-bold group inline-flex items-center gap-1">
            <span className="text-brand transition-transform group-hover:scale-105 inline-block">Drift</span>
            <span className="text-ink">Control</span>
          </Link>
          {isDbaOperatorPanel && (
            <div className="mt-2 flex items-center gap-2 text-sm text-muted">
              <Database size={16} className="text-brand" />
              Панель АБД
            </div>
          )}
        </div>

        <nav className="flex-1 overflow-y-auto p-4 space-y-1">
          {filteredNav.map((item) => {
            const active = item.to === activeNavTo;
            return (
              <Link
                key={item.to}
                to={item.to}
                onClick={() => setSidebarOpen(false)}
                className={`nav-link ${active ? 'nav-link-active' : 'nav-link-inactive'}`}
              >
                <span className={`transition-transform duration-300 ${active ? 'scale-110' : ''}`}>{item.icon}</span>
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="shrink-0 p-4 border-t border-[var(--border)]">
          <Link
            to="/me"
            onClick={() => setSidebarOpen(false)}
            className="block rounded-xl p-3 hover:bg-brand/5 border border-transparent hover:border-brand/20 transition-all duration-300 group"
          >
            <div className="flex items-center gap-3">
              <div className="w-9 h-9 rounded-full bg-brand/10 flex items-center justify-center text-brand group-hover:scale-110 transition-transform duration-300">
                <UserCircle size={20} />
              </div>
              <div className="min-w-0">
                <div className="text-sm font-medium truncate">{user?.fullName}</div>
                <div className="text-xs text-muted">{primaryRoleLabel}</div>
              </div>
            </div>
          </Link>
          <Button variant="ghost" size="sm" className="mt-2 w-full justify-start hover:text-danger" onClick={() => logout()}>
            <LogOut size={16} className="mr-2" /> Выйти
          </Button>
        </div>
      </aside>

      {sidebarOpen && (
        <div className="fixed inset-0 bg-black/60 backdrop-blur-sm z-30 lg:hidden" onClick={() => setSidebarOpen(false)} />
      )}

      <div className="flex-1 flex flex-col min-w-0 relative">
        <header className="sticky top-0 z-20 glass border-b border-[var(--border)] px-4 py-3 flex flex-col gap-2">
          <div className="flex items-center gap-4">
            <button className="lg:hidden p-2 rounded-xl hover:bg-asphalt/80 transition-colors" onClick={() => setSidebarOpen(!sidebarOpen)}>
              {sidebarOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
            <h1 className="font-display text-lg font-semibold">{pageTitle}</h1>
          </div>
          <SystemDbStatus />
        </header>
        <main className="flex-1 p-4 md:p-6 lg:p-8 overflow-auto">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
