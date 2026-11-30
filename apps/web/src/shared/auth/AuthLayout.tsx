import { Link } from 'react-router-dom';
import { Trophy, Flag, Users, Zap } from 'lucide-react';

const PARTICLES = Array.from({ length: 12 }, (_, i) => ({
  left: `${8 + (i * 7.5) % 85}%`,
  top: `${10 + (i * 11) % 80}%`,
  delay: `${i * 0.6}s`,
  size: i % 3 === 0 ? 6 : 4,
}));

const SPEED_LINES = Array.from({ length: 5 }, (_, i) => ({
  top: `${15 + i * 18}%`,
  width: `${40 + i * 15}%`,
  delay: `${i * 0.8}s`,
}));

interface AuthLayoutProps {
  children: React.ReactNode;
  title: string;
  subtitle: string;
}

export function AuthLayout({ children, title, subtitle }: AuthLayoutProps) {
  return (
    <div className="auth-shell flex flex-col lg:flex-row">
      <div className="auth-backdrop" aria-hidden>
        <div className="auth-mesh" />
        <div className="auth-grid" />
        {PARTICLES.map((p, i) => (
          <div
            key={i}
            className="particle"
            style={{ left: p.left, top: p.top, animationDelay: p.delay, width: p.size, height: p.size }}
          />
        ))}
        {SPEED_LINES.map((l, i) => (
          <div
            key={i}
            className="speed-line"
            style={{ top: l.top, width: l.width, left: '10%', animationDelay: l.delay }}
          />
        ))}
      </div>

      <div className="hidden lg:flex lg:w-1/2 relative flex-col justify-between p-10 xl:p-12 animate-slide-in-left min-h-0 lg:min-h-screen lg:sticky lg:top-0 lg:h-screen">
        <Link to="/public" className="font-display text-2xl font-bold">
          Drift<span className="gradient-text">Control</span>
        </Link>

        <div className="space-y-8">
          <div>
            <h1 className="font-display text-4xl xl:text-5xl font-bold leading-tight mb-4">
              Дрифт.<br />
              <span className="gradient-text">Под контролем.</span>
            </h1>
            <p className="text-muted text-lg max-w-md leading-relaxed">
              Единая платформа для организаторов, судей и пилотов — от заявки до финального протокола.
            </p>
            <Link to="/public" className="mt-4 inline-flex items-center gap-2 text-sm font-medium text-brand hover:underline">
              Публичные чемпионаты и результаты →
            </Link>
          </div>

          <div className="grid grid-cols-2 gap-4 stagger">
            {[
              { icon: Trophy, label: 'Чемпионаты', value: 'RDS 2026' },
              { icon: Flag, label: 'Этапы', value: '4+ трека' },
              { icon: Users, label: 'Пилоты', value: '20+' },
              { icon: Zap, label: 'Результаты', value: 'Live' },
            ].map((item) => (
              <div key={item.label} className="glass rounded-xl p-4 flex items-center gap-3">
                <div className="p-2 rounded-lg bg-brand/10 text-brand shrink-0">
                  <item.icon size={20} />
                </div>
                <div className="min-w-0">
                  <p className="text-xs text-muted">{item.label}</p>
                  <p className="font-semibold text-sm truncate">{item.value}</p>
                </div>
              </div>
            ))}
          </div>
        </div>

        <p className="text-xs text-muted">© 2026 DriftControl · Российская серия дрифта</p>
      </div>

      <div className="flex-1 flex items-start lg:items-center justify-center px-4 py-6 sm:px-6 sm:py-10 lg:py-8 pb-[max(1.5rem,env(safe-area-inset-bottom))]">
        <div className="w-full max-w-md animate-slide-in-right">
          <div className="lg:hidden text-center mb-5 sm:mb-8 animate-fade-in-down">
            <Link to="/public" className="font-display text-xl sm:text-2xl font-bold">
              Drift<span className="gradient-text">Control</span>
            </Link>
          </div>

          <div className="glass-card p-5 sm:p-8 lg:p-10 shadow-glow">
            <div className="mb-6 sm:mb-8 animate-fade-in-up">
              <h2 className="font-display text-xl sm:text-2xl font-bold mb-2">{title}</h2>
              <p className="text-muted text-sm">{subtitle}</p>
            </div>
            {children}
          </div>
        </div>
      </div>
    </div>
  );
}