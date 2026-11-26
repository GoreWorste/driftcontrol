import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { api } from '../api/client';
import { Button } from './Button';

export function ApplicationForm() {
  const qc = useQueryClient();
  const [stageId,setStage] = useState(''); const [carId,setCar] = useState(''); const [number,setNumber] = useState('');
  const { data: stages } = useQuery({ queryKey:['stages'], queryFn:()=>api<{id:string;name:string;status:string}[]>('/stages') });
  const { data: cars } = useQuery({ queryKey:['me-cars'], queryFn:()=>api<{items:{id:string;make:string;model:string}[]}>('/me/cars') });
  const mutation = useMutation({ mutationFn:()=>api('/applications',{ method:'POST',body:JSON.stringify({stageId,carId,carNumber:Number(number)}) }),
    onSuccess:()=>{ qc.invalidateQueries({queryKey:['me-applications']}); qc.invalidateQueries({queryKey:['applications']}); qc.invalidateQueries({queryKey:['dashboard-stats']}); } });
  return <form className="glass rounded-xl p-4 space-y-3" onSubmit={e=>{e.preventDefault();mutation.mutate();}}>
    <h3 className="font-semibold">Подать заявку</h3>
    <div className="flex flex-wrap gap-3">
      <label>Этап<select className="block bg-surface border rounded p-2" required value={stageId} onChange={e=>setStage(e.target.value)}><option value="">Выберите этап</option>{stages?.filter(s=>s.status==='REGISTRATION_OPEN').map(s=><option key={s.id} value={s.id}>{s.name}</option>)}</select></label>
      <label>Автомобиль<select className="block bg-surface border rounded p-2" required value={carId} onChange={e=>setCar(e.target.value)}><option value="">Выберите автомобиль</option>{cars?.items.map(c=><option key={c.id} value={c.id}>{c.make} {c.model}</option>)}</select></label>
      <label>Стартовый номер<input className="block bg-surface border rounded p-2 w-36" required type="number" min="1" max="9999" value={number} onChange={e=>setNumber(e.target.value)}/></label>
    </div>
    <Button disabled={mutation.isPending} type="submit">{mutation.isPending?'Отправка...':'Отправить заявку'}</Button>
    {mutation.isError && <p role="alert" className="text-red-400">{mutation.error.message}</p>}
    {mutation.isSuccess && <p role="status">Заявка отправлена</p>}
  </form>;
}
