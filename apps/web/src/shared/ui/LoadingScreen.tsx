export function LoadingScreen({ label = 'Загрузка' }: { label?: string }) {
  return (
    <div className="min-h-screen flex flex-col items-center justify-center gap-6 auth-bg">
      <div className="auth-mesh" />
      <div className="relative z-10 flex flex-col items-center gap-4 animate-fade-in">
        <div className="font-display text-2xl font-bold">
          Drift<span className="gradient-text">Control</span>
        </div>
        <div className="loader-ring" />
        <p className="text-sm text-muted animate-pulse">{label}...</p>
      </div>
    </div>
  );
}
