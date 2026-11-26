import { useState, type FormEvent } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api } from '../shared/api/client';
import { PageHeader } from '../shared/ui/PageHeader';
import { QueryError, QueryLoader } from '../shared/ui/QueryState';

interface CarClass {
  id: string;
  code: string;
  nameRu: string;
  nameEn: string | null;
  sortOrder: number;
  isActive: boolean;
  carsCount: number;
}

interface ApplicationStatus {
  id: string;
  code: string;
  nameRu: string;
  isActive: boolean;
  applicationsCount: number;
}

interface Dictionaries {
  carClasses: CarClass[];
  applicationStatuses: ApplicationStatus[];
}

function CarClassRow({ item, onSave, saving }: {
  item: CarClass;
  onSave: (id: string, data: { nameRu?: string; isActive?: boolean }) => void;
  saving: boolean;
}) {
  const [nameRu, setNameRu] = useState(item.nameRu);
  return (
    <tr className="border-b border-[var(--border)] last:border-0">
      <td className="px-3 py-3"><code>{item.code}</code></td>
      <td className="px-3 py-3"><input className="w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" value={nameRu} maxLength={80} onChange={(event) => setNameRu(event.target.value)} /></td>
      <td className="px-3 py-3 text-center">{item.carsCount}</td>
      <td className="px-3 py-3">{item.isActive ? 'Активен' : 'Отключён'}</td>
      <td className="px-3 py-3">
        <div className="flex flex-wrap gap-2">
          <button className="rounded-lg bg-brand px-3 py-2 text-xs font-medium text-black disabled:opacity-50" disabled={saving || nameRu.trim() === item.nameRu || nameRu.trim().length < 2} onClick={() => onSave(item.id, { nameRu: nameRu.trim() })}>Сохранить</button>
          <button className="rounded-lg border border-[var(--border)] px-3 py-2 text-xs disabled:opacity-50" disabled={saving} onClick={() => onSave(item.id, { isActive: !item.isActive })}>{item.isActive ? 'Отключить' : 'Включить'}</button>
        </div>
      </td>
    </tr>
  );
}

export function DictionariesPage() {
  const client = useQueryClient();
  const query = useQuery({ queryKey: ['dictionaries'], queryFn: () => api<Dictionaries>('/dictionaries') });
  const refresh = () => client.invalidateQueries({ queryKey: ['dictionaries'] });
  const createClass = useMutation({
    mutationFn: (input: { code: string; nameRu: string }) => api('/dictionaries/car-classes', { method: 'POST', body: JSON.stringify(input) }),
    onSuccess: refresh,
  });
  const updateClass = useMutation({
    mutationFn: ({ id, ...input }: { id: string; nameRu?: string; isActive?: boolean }) => api(`/dictionaries/car-classes/${id}`, { method: 'PATCH', body: JSON.stringify(input) }),
    onSuccess: refresh,
  });

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    createClass.mutate({ code: String(form.get('code')).trim().toUpperCase(), nameRu: String(form.get('nameRu')).trim() });
    event.currentTarget.reset();
  }

  if (query.isLoading) return <QueryLoader />;
  if (query.isError || !query.data) return <QueryError message="Не удалось загрузить справочники. Проверьте права доступа и подключение к API." />;

  return (
    <div className="space-y-6">
      <PageHeader title="Справочники" subtitle="Управление классами автомобилей и просмотр статусов заявок" />
      <section className="glass-card p-5">
        <h2 className="font-display text-lg font-semibold">Классы автомобилей</h2>
        <form onSubmit={submit} className="mt-4 grid gap-3 sm:grid-cols-[1fr_2fr_auto]">
          <input name="code" required minLength={2} maxLength={20} pattern="[A-Za-z0-9_-]+" placeholder="Код, например PRO" className="rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" />
          <input name="nameRu" required minLength={2} maxLength={80} placeholder="Название класса" className="rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2" />
          <button className="rounded-lg bg-brand px-4 py-2 font-medium text-black disabled:opacity-50" disabled={createClass.isPending}>Добавить класс</button>
        </form>
        {createClass.isError && <p className="mt-3 text-sm text-danger">{createClass.error.message}</p>}
        {updateClass.isError && <p className="mt-3 text-sm text-danger">{updateClass.error.message}</p>}
        <div className="mt-5 overflow-x-auto">
          <table className="w-full min-w-[680px] text-left text-sm">
            <thead className="text-xs uppercase text-muted"><tr><th className="px-3 py-2">Код</th><th className="px-3 py-2">Название</th><th className="px-3 py-2 text-center">Автомобили</th><th className="px-3 py-2">Состояние</th><th className="px-3 py-2">Действия</th></tr></thead>
            <tbody>{query.data.carClasses.map((item) => <CarClassRow key={item.id} item={item} onSave={(id, input) => updateClass.mutate({ id, ...input })} saving={updateClass.isPending} />)}</tbody>
          </table>
        </div>
      </section>
      <section className="glass-card p-5">
        <h2 className="font-display text-lg font-semibold">Статусы заявок</h2>
        <p className="mt-1 text-sm text-muted">Коды системные: их названия показываются для справки и не меняются через интерфейс.</p>
        <div className="mt-4 grid gap-2 sm:grid-cols-2 xl:grid-cols-3">
          {query.data.applicationStatuses.map((item) => (
            <div key={item.id} className="rounded-xl border border-[var(--border)] bg-asphalt/40 p-3">
              <div className="flex items-center justify-between gap-2"><b>{item.nameRu}</b><code className="text-xs text-muted">{item.code}</code></div>
              <p className="mt-2 text-xs text-muted">{item.applicationsCount} заявок · {item.isActive ? 'активен' : 'отключён'}</p>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
