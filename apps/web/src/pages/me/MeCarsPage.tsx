import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Car } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Button } from '../../shared/ui/Button';
import { Card } from '../../shared/ui/Card';
import { QueryError, QueryLoader } from '../../shared/ui/QueryState';

interface Vehicle {
  id: string;
  make: string;
  model: string;
  year: number;
  vin: string | null;
  carClass: string;
  carClassId: string;
}

const freshForm = () => ({ make: '', model: '', year: String(new Date().getFullYear()), vin: '', carClassId: '' });
const inputClass = 'mt-1 block w-full rounded-lg border border-[var(--border)] bg-asphalt px-3 py-2';

export function MeCarsPage() {
  const queryClient = useQueryClient();
  const [form, setForm] = useState(freshForm);
  const [editing, setEditing] = useState<string | null>(null);
  const [showForm, setShowForm] = useState(false);
  const cars = useQuery({
    queryKey: ['me-cars'], queryFn: () => api<{ items: Vehicle[] }>('/me/cars'),
  });
  const classes = useQuery({
    queryKey: ['me-car-classes'], queryFn: () => api<{ id: string; label: string }[]>('/me/cars/classes'),
    enabled: showForm,
  });

  const save = useMutation({
    mutationFn: () => api(editing ? `/me/cars/${editing}` : '/me/cars', {
      method: editing ? 'PUT' : 'POST',
      body: JSON.stringify({ ...form, year: Number(form.year), vin: form.vin.trim() || null }),
    }),
    onSuccess: async () => {
      setShowForm(false);
      setEditing(null);
      setForm(freshForm());
      await queryClient.invalidateQueries({ queryKey: ['me-cars'] });
    },
  });
  const remove = useMutation({
    mutationFn: (id: string) => api(`/me/cars/${id}`, { method: 'DELETE' }),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['me-cars'] }),
  });

  function edit(car?: Vehicle) {
    setEditing(car?.id ?? null);
    setForm(car ? { make: car.make, model: car.model, year: String(car.year), vin: car.vin ?? '', carClassId: car.carClassId } : freshForm());
    save.reset();
    setShowForm(true);
  }

  if (cars.isLoading) return <QueryLoader />;
  if (cars.isError) return <QueryError message="Не удалось загрузить автомобили." />;

  return (
    <div className="space-y-4">
      <Button onClick={() => edit()}>Добавить автомобиль</Button>
      {showForm && (
        <Card title={editing ? 'Редактирование автомобиля' : 'Новый автомобиль'}>
          <form className="grid gap-4 sm:grid-cols-2" onSubmit={(event) => { event.preventDefault(); save.mutate(); }}>
            <label className="text-sm">Марка<input className={inputClass} required maxLength={80} value={form.make} onChange={(event) => setForm({ ...form, make: event.target.value })} /></label>
            <label className="text-sm">Модель<input className={inputClass} required maxLength={80} value={form.model} onChange={(event) => setForm({ ...form, model: event.target.value })} /></label>
            <label className="text-sm">Год<input className={inputClass} required type="number" min={1900} max={new Date().getFullYear() + 1} value={form.year} onChange={(event) => setForm({ ...form, year: event.target.value })} /></label>
            <label className="text-sm">Класс<select className={inputClass} required value={form.carClassId} onChange={(event) => setForm({ ...form, carClassId: event.target.value })}>
              <option value="">Выберите класс</option>
              {classes.data?.map((category) => <option key={category.id} value={category.id}>{category.label}</option>)}
            </select></label>
            <label className="text-sm sm:col-span-2">VIN<input className={inputClass} maxLength={32} pattern="[A-Za-z0-9]*" value={form.vin} onChange={(event) => setForm({ ...form, vin: event.target.value })} /></label>
            {classes.isError && <p role="alert" className="text-sm text-danger sm:col-span-2">Не удалось загрузить классы.</p>}
            {save.error && <p role="alert" className="text-sm text-danger sm:col-span-2">{save.error.message}</p>}
            <div className="flex gap-2 sm:col-span-2">
              <Button type="submit" disabled={save.isPending || !classes.data?.some((category) => category.id === form.carClassId)}>Сохранить</Button>
              <Button type="button" variant="secondary" onClick={() => setShowForm(false)}>Отмена</Button>
            </div>
          </form>
        </Card>
      )}
      {remove.error && <p role="alert" className="text-sm text-danger">{remove.error.message}</p>}
      {!cars.data?.items.length && <Card><p className="text-muted">У вашего профиля пока нет автомобилей.</p></Card>}
      <div className="grid gap-4 md:grid-cols-2">
        {cars.data?.items.map((car) => (
          <Card key={car.id}>
            <div className="flex items-start gap-3">
              <div className="rounded-lg bg-brand/10 p-2 text-brand"><Car size={24} /></div>
              <div>
                <h3 className="font-semibold">{car.make} {car.model}</h3>
                <p className="text-sm text-muted">{car.year} · {car.carClass}</p>
                {car.vin && <p className="mt-1 font-mono text-xs text-muted">VIN {car.vin}</p>}
              </div>
            </div>
            <div className="mt-4 flex flex-wrap gap-2">
              <Button size="sm" variant="secondary" onClick={() => edit(car)}>Изменить</Button>
              <Button size="sm" variant="ghost" disabled={remove.isPending} onClick={() => {
                if (window.confirm('Убрать автомобиль из списка доступных для подачи заявок?')) remove.mutate(car.id);
              }}>Архивировать</Button>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}
