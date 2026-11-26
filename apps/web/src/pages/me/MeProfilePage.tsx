import { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';
import { Button } from '../../shared/ui/Button';
import { useAuth } from '../../shared/auth/AuthContext';

interface ProfileData {
  login: string;
  email: string;
  fullName: string;
  phone: string | null;
  driver: {
    firstName: string;
    lastName: string;
    birthDate: string | null;
    licenseNo: string | null;
    city: string | null;
    experienceYears: number | null;
    isProfileComplete: boolean;
    team: { name: string; city: string | null } | null;
  } | null;
}

export function MeProfilePage() {
  const { hasRole, refreshUser } = useAuth();
  const qc = useQueryClient();
  const { data, isLoading } = useQuery({
    queryKey: ['me-profile'],
    queryFn: () => api<ProfileData>('/me/profile'),
  });

  const [account, setAccount] = useState({ fullName: '', email: '', phone: '' });
  const [driver, setDriver] = useState({
    firstName: '', lastName: '', birthDate: '', licenseNo: '', city: '', experienceYears: '',
  });

  useEffect(() => {
    if (data) {
      setAccount({ fullName: data.fullName, email: data.email, phone: data.phone ?? '' });
      if (data.driver) {
        setDriver({
          firstName: data.driver.firstName,
          lastName: data.driver.lastName,
          birthDate: data.driver.birthDate ?? '',
          licenseNo: data.driver.licenseNo ?? '',
          city: data.driver.city ?? '',
          experienceYears: data.driver.experienceYears?.toString() ?? '',
        });
      }
    }
  }, [data]);

  const saveAccount = useMutation({
    mutationFn: () => api('/me/profile', { method: 'PATCH', body: JSON.stringify(account) }),
    onSuccess: () => { qc.invalidateQueries({ queryKey: ['me-profile'] }); refreshUser(); },
  });

  const saveDriver = useMutation({
    mutationFn: () => api('/me/driver', {
      method: 'PATCH',
      body: JSON.stringify({
        ...driver,
        experienceYears: driver.experienceYears ? Number(driver.experienceYears) : undefined,
      }),
    }),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['me-profile', 'me-cabinet'] }),
  });

  if (isLoading) return <div className="text-muted">Загрузка...</div>;

  const inputClass = 'w-full px-3 py-2 rounded-lg bg-asphalt border border-[var(--border)] text-sm';

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <Card title="Учётная запись">
        <div className="space-y-4">
          <div>
            <label className="text-xs text-muted mb-1 block">Логин</label>
            <input className={inputClass} value={data?.login ?? ''} disabled />
          </div>
          <div>
            <label className="text-xs text-muted mb-1 block">ФИО</label>
            <input className={inputClass} value={account.fullName} onChange={(e) => setAccount({ ...account, fullName: e.target.value })} />
          </div>
          <div>
            <label className="text-xs text-muted mb-1 block">Email</label>
            <input className={inputClass} type="email" value={account.email} onChange={(e) => setAccount({ ...account, email: e.target.value })} />
          </div>
          <div>
            <label className="text-xs text-muted mb-1 block">Телефон</label>
            <input className={inputClass} value={account.phone} onChange={(e) => setAccount({ ...account, phone: e.target.value })} />
          </div>
          <Button onClick={() => saveAccount.mutate()} disabled={saveAccount.isPending}>
            {saveAccount.isPending ? 'Сохранение...' : 'Сохранить'}
          </Button>
        </div>
      </Card>

      {hasRole('DRIVER') && data?.driver && (
        <Card title="Профиль пилота">
          <div className="space-y-4">
            {!data.driver.isProfileComplete && (
              <p className="text-sm text-warning">Профиль не завершён — заполните обязательные поля</p>
            )}
            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="text-xs text-muted mb-1 block">Имя</label>
                <input className={inputClass} value={driver.firstName} onChange={(e) => setDriver({ ...driver, firstName: e.target.value })} />
              </div>
              <div>
                <label className="text-xs text-muted mb-1 block">Фамилия</label>
                <input className={inputClass} value={driver.lastName} onChange={(e) => setDriver({ ...driver, lastName: e.target.value })} />
              </div>
            </div>
            <div>
              <label className="text-xs text-muted mb-1 block">Дата рождения</label>
              <input className={inputClass} type="date" value={driver.birthDate} onChange={(e) => setDriver({ ...driver, birthDate: e.target.value })} />
            </div>
            <div>
              <label className="text-xs text-muted mb-1 block">Номер лицензии</label>
              <input className={inputClass} value={driver.licenseNo} onChange={(e) => setDriver({ ...driver, licenseNo: e.target.value })} />
            </div>
            <div>
              <label className="text-xs text-muted mb-1 block">Город</label>
              <input className={inputClass} value={driver.city} onChange={(e) => setDriver({ ...driver, city: e.target.value })} />
            </div>
            <div>
              <label className="text-xs text-muted mb-1 block">Стаж (лет)</label>
              <input className={inputClass} type="number" min={0} value={driver.experienceYears} onChange={(e) => setDriver({ ...driver, experienceYears: e.target.value })} />
            </div>
            {data.driver.team && (
              <p className="text-sm text-muted">Команда: {data.driver.team.name}{data.driver.team.city ? ` (${data.driver.team.city})` : ''}</p>
            )}
            <Button onClick={() => saveDriver.mutate()} disabled={saveDriver.isPending}>
              {saveDriver.isPending ? 'Сохранение...' : 'Сохранить профиль пилота'}
            </Button>
          </div>
        </Card>
      )}
    </div>
  );
}
