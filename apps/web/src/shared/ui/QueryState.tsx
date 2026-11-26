export function QueryLoader() {
  return (
    <div className="flex justify-center py-16">
      <div className="loader-ring" />
    </div>
  );
}

export function QueryError({ message }: { message?: string }) {
  return (
    <div className="glass-card p-6 text-center text-danger">
      {message || 'Не удалось загрузить данные'}
    </div>
  );
}
