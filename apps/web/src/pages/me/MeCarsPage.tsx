import { useQuery } from '@tanstack/react-query';
import { Car } from 'lucide-react';
import { api } from '../../shared/api/client';
import { Card } from '../../shared/ui/Card';

export function MeCarsPage() {
  const { data, isLoading } = useQuery({
    queryKey: ['me-cars'],
    queryFn: () => api<{ items: { id: string; make: string; model: string; year: number; vin: string | null; carClass: string }[] }>('/me/cars'),
  });

  if (isLoading) return <div className="text-muted">Загрузка...</div>;

  if (!data?.items.length) {
    return (
      <Card>
        <p className="text-muted">Автомобили не привязаны к вашему профилю пилота.</p>
      </Card>
    );
  }

  return (
    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
      {data.items.map((car) => (
        <Card key={car.id}>
          <div className="flex items-start gap-3">
            <div className="p-2 rounded-lg bg-brand/10 text-brand">
              <Car size={24} />
            </div>
            <div>
              <h3 className="font-semibold">{car.make} {car.model}</h3>
              <p className="text-sm text-muted">{car.year} · {car.carClass}</p>
              {car.vin && <p className="text-xs text-muted mt-1 font-mono">VIN: {car.vin}</p>}
            </div>
          </div>
        </Card>
      ))}
    </div>
  );
}
