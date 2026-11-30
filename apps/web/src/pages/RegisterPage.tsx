import { useState } from 'react';
import { Link } from 'react-router-dom';
import { User, Lock, Mail, Phone, ArrowRight, UserPlus } from 'lucide-react';
import { useAuth } from '../shared/auth/AuthContext';
import { AuthLayout } from '../shared/auth/AuthLayout';
import { Button } from '../shared/ui/Button';
import { Input } from '../shared/ui/Input';

export function RegisterPage() {
  const { register } = useAuth();
  const [form, setForm] = useState({
    login: '',
    email: '',
    fullName: '',
    phone: '',
    password: '',
    confirmPassword: '',
    accountType: 'DRIVER' as 'DRIVER' | 'SPECTATOR',
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const update = (field: string, value: string) => setForm((f) => ({ ...f, [field]: value }));

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');

    if (form.password.length < 8) {
      setError('Пароль должен быть не менее 8 символов');
      return;
    }
    if (form.password !== form.confirmPassword) {
      setError('Пароли не совпадают');
      return;
    }

    setLoading(true);
    try {
      await register({
        login: form.login,
        email: form.email,
        fullName: form.fullName,
        phone: form.phone || undefined,
        password: form.password,
        accountType: form.accountType,
      });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Ошибка регистрации');
    } finally {
      setLoading(false);
    }
  };

  return (
    <AuthLayout
      title="Регистрация"
      subtitle="Аккаунт пилота для заявок или зрителя для покупки билетов"
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="p-3.5 rounded-xl bg-danger/10 border border-danger/20 text-danger text-sm animate-scale-in">
            {error}
          </div>
        )}

        <div className="grid grid-cols-2 gap-2">
          {([['DRIVER', 'Пилот'], ['SPECTATOR', 'Зритель']] as const).map(([value, label]) =>
            <button key={value} type="button" onClick={() => update('accountType', value)}
              className={`rounded-xl border px-3 py-2.5 text-sm ${form.accountType === value ? 'border-brand bg-brand/10 text-brand' : 'border-[var(--border)] text-muted'}`}>{label}</button>)}
        </div>

        <Input
          label="ФИО"
          icon={<UserPlus size={18} />}
          value={form.fullName}
          onChange={(e) => update('fullName', e.target.value)}
          placeholder="Иванов Иван"
          required
        />

        <div className="grid grid-cols-2 gap-3">
          <Input
            label="Логин"
            icon={<User size={18} />}
            value={form.login}
            onChange={(e) => update('login', e.target.value)}
            placeholder="pilot42"
            required
            autoComplete="username"
          />
          <Input
            label="Телефон"
            icon={<Phone size={18} />}
            value={form.phone}
            onChange={(e) => update('phone', e.target.value)}
            placeholder="+7..."
          />
        </div>

        <Input
          label="Email"
          type="email"
          icon={<Mail size={18} />}
          value={form.email}
          onChange={(e) => update('email', e.target.value)}
          placeholder="pilot@mail.ru"
          required
          autoComplete="email"
        />

        <div className="grid grid-cols-2 gap-3">
          <Input
            label="Пароль"
            type="password"
            icon={<Lock size={18} />}
            value={form.password}
            onChange={(e) => update('password', e.target.value)}
            placeholder="мин. 8 символов"
            required
            autoComplete="new-password"
          />
          <Input
            label="Подтверждение"
            type="password"
            icon={<Lock size={18} />}
            value={form.confirmPassword}
            onChange={(e) => update('confirmPassword', e.target.value)}
            placeholder="повторите"
            required
            autoComplete="new-password"
          />
        </div>

        <Button type="submit" className="w-full group" size="lg" glow disabled={loading}>
          {loading ? (
            <span className="flex items-center gap-2">
              <span className="loader-dots"><span /><span /><span /></span>
              Создание...
            </span>
          ) : (
            <span className="flex items-center gap-2">
              Создать аккаунт
              <ArrowRight size={18} className="transition-transform group-hover:translate-x-1" />
            </span>
          )}
        </Button>
      </form>

      <p className="mt-6 pt-6 border-t border-[var(--border)] text-sm text-muted text-center">
        Уже есть аккаунт?{' '}
        <Link to="/login" className="text-brand font-medium hover:underline">
          Войти
        </Link>
      </p>
    </AuthLayout>
  );
}
