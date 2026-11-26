import { NavLink, Outlet } from 'react-router-dom';
import { UserCircle } from 'lucide-react';
import { useAuth } from '../../shared/auth/AuthContext';
import { filterMeTabs } from './meNav';

export function MeLayout() {
  const { user, hasPermission, primaryRoleLabel } = useAuth();
  const tabs = filterMeTabs(user?.roles ?? [], hasPermission);

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="glass-card p-6 flex items-center gap-5">
        <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-brand/20 to-brand/5 flex items-center justify-center text-brand shadow-glow-sm animate-float">
          <UserCircle size={36} />
        </div>
        <div>
          <h2 className="font-display text-2xl font-bold">{user?.fullName}</h2>
          <p className="text-muted">{primaryRoleLabel} · @{user?.login}</p>
        </div>
      </div>

      <nav className="flex flex-wrap gap-1 border-b border-[var(--border)] pb-0">
        {tabs.map((tab) => (
          <NavLink
            key={tab.to}
            to={tab.to}
            end={tab.end}
            className={({ isActive }) =>
              `px-4 py-2.5 text-sm font-medium transition-all duration-300 rounded-t-xl ${
                isActive ? 'tab-active bg-brand/5' : 'text-muted hover:text-ink hover:bg-asphalt/50'
              }`
            }
          >
            {tab.label}
          </NavLink>
        ))}
      </nav>

      <div className="page-enter">
        <Outlet />
      </div>
    </div>
  );
}
