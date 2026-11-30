import { useState } from 'react';
import { Link } from 'react-router-dom';
import { User, Lock, ArrowRight, Sparkles, Ticket } from 'lucide-react';
import { useAuth } from '../shared/auth/AuthContext';
import { AuthLayout } from '../shared/auth/AuthLayout';
import { Button } from '../shared/ui/Button';
import { Input } from '../shared/ui/Input';
import { SystemDbStatus } from '../shared/layout/SystemDbStatus';

const DEMO_USERS = [
  { login: 'dba', role: 'Администратор БД', color: 'from-purple-500/20 to-purple-500/5' },
  { login: 'chief', role: 'Главный организатор', color: 'from-brand/20 to-brand/5' },
  { login: 'organizer', role: 'Организатор', color: 'from-blue-500/20 to-blue-500/5' },
  { login: 'judge', role: 'Судья', color: 'from-amber-500/20 to-amber-500/5' },
  { login: 'driver1', role: 'Пилот', color: 'from-green-500/20 to-green-500/5' },
  { login: 'guest', role: 'Гость — зритель', color: 'from-slate-500/20 to-slate-500/5' },
];
const showDemoAccounts = import.meta.env.DEV && ['localhost', '127.0.0.1', '[::1]'].includes(window.location.hostname);

export function LoginPage() {
  const { login } = useAuth();
  const [loginStr, setLoginStr] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await login(loginStr, password);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Ошибка входа');
    } finally {
      setLoading(false);
    }
  };

  const quickLogin = async (demoLogin: string) => {
        setLoginStr(demoLogin);
    setPassword('password123');
    setError('');
    setLoading(true);
    try {
      await login(demoLogin, 'password123');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Ошибка входа');
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthLayout title="Добро пожаловать" subtitle="Войдите в свой аккаунт DriftControl">
      <Link
        to="/public"
        className="mb-4 flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between rounded-xl border border-[var(--border)] px-4 py-3 text-sm hover:border-brand/40 hover:bg-brand/5"
      >
        <span className="flex items-start sm:items-center gap-2 min-w-0">
          <Ticket size={16} className="text-brand shrink-0 mt-0.5 sm:mt-0" />
          <span>Календарь, результаты и билеты — без входа</span>
        </span>
        <ArrowRight size={16} className="text-brand shrink-0 self-end sm:self-auto" />
      </Link>
      <div className="mb-5"><SystemDbStatus /></div>
      <form onSubmit={handleSubmit} className="space-y-5">
        {error && (
          <div className="p-3.5 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm animate-scale-in">
            {error}
          </div>
        )}

        <Input
          label="Логин"
          icon={<User size={18} />}
          value={loginStr}
          onChange={(e) => setLoginStr(e.target.value)}
          placeholder="Введите логин"
          required
          autoComplete="username"
        />

        <Input
          label="Пароль"
          type="password"
          icon={<Lock size={18} />}
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          placeholder="••••••••"
          required
          autoComplete="current-password"
        />

        <Button type="submit" className="w-full group" size="lg" glow disabled={loading}>
          {loading ? (
            <span className="flex items-center gap-2">
              <span className="loader-dots"><span /><span /><span /></span>
              Вход...
            </span>
          ) : (
            <span className="flex items-center gap-2">
              Войти
              <ArrowRight size={18} className="transition-transform group-hover:translate-x-1" />
            </span>
          )}
        </Button>
      </form>

      <div className="mt-6 pt-6 border-t border-[var(--border)]">
        <p className="text-sm text-muted text-center mb-4">
          Нет аккаунта?{' '}
          <Link to="/register" className="text-brand font-medium hover:underline">
            Зарегистрироваться
          </Link>
        </p>

        {showDemoAccounts && <><div className="flex items-center gap-2 mb-3">
          <Sparkles size={14} className="text-brand" />
          <p className="text-xs text-muted">Быстрый вход — демо (password123)</p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
          {DEMO_USERS.map((u) => (
            <button
              key={u.login}
              type="button"
              onClick={() => quickLogin(u.login)}
              disabled={loading}
              className={`text-left p-3 rounded-xl bg-gradient-to-br ${u.color} border border-[var(--border)] hover:border-brand/30 hover:scale-[1.02] active:scale-[0.98] transition-all duration-300 disabled:opacity-50`}
            >
              <span className="font-medium text-sm">{u.login}</span>
              <span className="block text-xs text-muted mt-0.5">{u.role}</span>
            </button>
          ))}
        </div></>}
      </div>
    </AuthLayout>
  );
}
