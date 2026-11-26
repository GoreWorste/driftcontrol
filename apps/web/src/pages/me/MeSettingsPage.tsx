import { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { useAuth } from '../../shared/auth/AuthContext';

interface Settings {
  theme: string;
  locale: string;
  dateFormat: string;
  pageSize: number;
}

export function MeSettingsPage() {
  const { refreshUser } = useAuth();
  const qc = useQueryClient();
  const { data, isLoading } = useQuery({
    queryKey: ['me-profile'],
    queryFn: () => api<{ settings: Settings | null }>('/me/profile'),
  });

  const [settings, setSettings] = useState<Settings>({
    theme: 'dark', locale: 'ru', dateFormat: 'DD.MM.YYYY', pageSize: 25,
  });

  useEffect(() => {
    if (data?.settings) setSettings(data.settings);
  }, [data]);

  const save = useMutation({
    mutationFn: () => api('/me/settings', { method: 'PUT', body: JSON.stringify(settings) }),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['me-profile'] });
      refreshUser();
      document.documentElement.setAttribute('data-theme', settings.theme);
    },
  });

  if (isLoading) return <div className="text-muted">Загрузка...</div>;

  const selectClass = 'w-full px-3 py-2 rounded-lg bg-asphalt border border-[var(--border)] text-sm';

  return (
    <Card title="Интерфейс" className="max-w-lg">
      <div className="space-y-4">
        <div>
          <label className="text-xs text-muted mb-1 block">Тема</label>
          <select className={selectClass} value={settings.theme} onChange={(e) => setSettings({ ...settings, theme: e.target.value })}>
            <option value="dark">Тёмная</option>
            <option value="light">Светлая</option>
          </select>
        </div>
        <div>
          <label className="text-xs text-muted mb-1 block">Язык</label>
          <select className={selectClass} value={settings.locale} onChange={(e) => setSettings({ ...settings, locale: e.target.value })}>
            <option value="ru">Русский</option>
            <option value="en">English</option>
          </select>
        </div>
        <div>
          <label className="text-xs text-muted mb-1 block">Формат даты</label>
          <select className={selectClass} value={settings.dateFormat} onChange={(e) => setSettings({ ...settings, dateFormat: e.target.value })}>
            <option value="DD.MM.YYYY">ДД.ММ.ГГГГ</option>
            <option value="YYYY-MM-DD">ГГГГ-ММ-ДД</option>
          </select>
        </div>
        <div>
          <label className="text-xs text-muted mb-1 block">Строк на странице</label>
          <select className={selectClass} value={settings.pageSize} onChange={(e) => setSettings({ ...settings, pageSize: Number(e.target.value) })}>
            {[10, 25, 50, 100].map((n) => <option key={n} value={n}>{n}</option>)}
          </select>
        </div>
        <Button onClick={() => save.mutate()} disabled={save.isPending}>
          {save.isPending ? 'Сохранение...' : 'Сохранить настройки'}
        </Button>
      </div>
    </Card>
  );
}
