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

interface TrackFields {
  name: string;
  city: string;
  address: string | null;
  lengthM: number | null;
  surface: string | null;
}

interface Track extends TrackFields {
  id: string;
  stagesCount: number;
}

interface Dictionaries {
  carClasses: CarClass[];
  applicationStatuses: ApplicationStatus[];
  tracks: Track[];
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
  const [editingTrack, setEditingTrack] = useState<Track | null>(null);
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
  const saveTrack = useMutation({
    mutationFn: ({ id, input }: { id: string | null; input: TrackFields }) =>
      api<Track>(id ? `/dictionaries/tracks/${id}` : '/dictionaries/tracks', {
        method: id ? 'PATCH' : 'POST',
        body: JSON.stringify(input),
      }),
    onSuccess: () => Promise.all([
      refresh(),
      client.invalidateQueries({ queryKey: ['stage-references'] }),
      client.invalidateQueries({ queryKey: ['stages'] }),
    ]),
  });

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    createClass.mutate({ code: String(form.get('code')).trim().toUpperCase(), nameRu: String(form.get('nameRu')).trim() });
    event.currentTarget.reset();
  }

  function submitTrack(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const target = event.currentTarget;
    const form = new FormData(target);
    const field = (name: string) => String(form.get(name) ?? '').trim();
    const length = field('lengthM');
    saveTrack.mutate({
      id: editingTrack?.id ?? null,
      input: {
        name: field('name'),
        city: field('city'),
        address: field('address') || null,
        lengthM: length ? Number(length) : null,
        surface: field('surface') || null,
      },
    }, {
      onSuccess: () => {
        target.reset();
        setEditingTrack(null);
      },
    });
  }

  function selectTrack(track: Track | null) {
    saveTrack.reset();
    setEditingTrack(track);
  }

  if (query.isLoading) return <QueryLoader />;
  if (query.isError || !query.data) return <QueryError message="Не удалось загрузить справочники. Проверьте права доступа и подключение к API." />;

  const trackInputClass = 'w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2';
  return (
    <div className="space-y-6">
      <PageHeader title="Справочники" subtitle="Трассы, классы автомобилей и статусы заявок" />
      <section className="glass-card p-5">
        <h2 className="font-display text-lg font-semibold">Трассы</h2>
        <form key={editingTrack?.id ?? 'new'} onSubmit={submitTrack} className="mt-4">
          <fieldset disabled={saveTrack.isPending} className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            <legend className="mb-3 text-sm font-medium">{editingTrack ? `Редактирование · ${editingTrack.name}` : 'Новая трасса'}</legend>
            <label className="space-y-1 text-sm"><span>Название</span><input className={trackInputClass} name="name" required minLength={2} maxLength={120} defaultValue={editingTrack?.name} /></label>
            <label className="space-y-1 text-sm"><span>Город</span><input className={trackInputClass} name="city" required minLength={2} maxLength={120} defaultValue={editingTrack?.city} /></label>
            <label className="space-y-1 text-sm"><span>Адрес</span><input className={trackInputClass} name="address" maxLength={240} defaultValue={editingTrack?.address ?? ''} /></label>
            <label className="space-y-1 text-sm"><span>Длина, м</span><input className={trackInputClass} name="lengthM" type="number" min={1} max={100000} step={1} defaultValue={editingTrack?.lengthM ?? ''} /></label>
            <label className="space-y-1 text-sm"><span>Покрытие</span><input className={trackInputClass} name="surface" maxLength={80} defaultValue={editingTrack?.surface ?? ''} /></label>
            <div className="flex flex-wrap items-end gap-2">
              <button className="rounded-lg bg-brand px-4 py-2 font-medium text-black disabled:opacity-50" disabled={saveTrack.isPending}>{editingTrack ? 'Сохранить трассу' : 'Добавить трассу'}</button>
              {editingTrack && <button type="button" className="rounded-lg border border-[var(--border)] px-4 py-2" onClick={() => selectTrack(null)}>Отменить</button>}
            </div>
          </fieldset>
        </form>
        {saveTrack.isError && <p role="alert" className="mt-3 text-sm text-danger">{saveTrack.error.message}</p>}
        {saveTrack.isSuccess && <p role="status" className="mt-3 text-sm text-muted">Трасса сохранена.</p>}
        <div className="mt-5 overflow-x-auto">
          <table className="w-full min-w-[680px] text-left text-sm">
            <thead className="text-xs uppercase text-muted"><tr>
              <th scope="col" className="px-3 py-2">Трасса</th>
              <th scope="col" className="px-3 py-2">Город и адрес</th>
              <th scope="col" className="px-3 py-2">Длина</th>
              <th scope="col" className="px-3 py-2">Покрытие</th>
              <th scope="col" className="px-3 py-2 text-center">Этапы</th>
              <th scope="col" className="px-3 py-2">Действия</th>
            </tr></thead>
            <tbody>
              {query.data.tracks.map((track) => (
                <tr key={track.id} className="border-b border-[var(--border)] last:border-0">
                  <td className="px-3 py-3 font-medium">{track.name}</td>
                  <td className="px-3 py-3">{track.city}{track.address ? `, ${track.address}` : ''}</td>
                  <td className="px-3 py-3">{track.lengthM === null ? '—' : `${track.lengthM} м`}</td>
                  <td className="px-3 py-3">{track.surface || '—'}</td>
                  <td className="px-3 py-3 text-center">{track.stagesCount}</td>
                  <td className="px-3 py-3"><button type="button" className="rounded-lg border border-[var(--border)] px-3 py-2 text-xs disabled:opacity-50" disabled={saveTrack.isPending} onClick={() => selectTrack(track)} aria-label={`Редактировать трассу ${track.name}`}>Редактировать</button></td>
                </tr>
              ))}
              {query.data.tracks.length === 0 && <tr><td colSpan={6} className="px-3 py-3 text-muted">Трасс пока нет.</td></tr>}
            </tbody>
          </table>
        </div>
      </section>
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
