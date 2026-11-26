export function Card({ title, children, className = '', action, hover = true }: {
  title?: string;
  children: React.ReactNode;
  className?: string;
  action?: React.ReactNode;
  hover?: boolean;
}) {
  return (
    <div className={`${hover ? 'glass-card' : 'glass rounded-2xl'} p-6 ${className}`}>
      {(title || action) && (
        <div className="flex items-center justify-between mb-4">
          {title && <h3 className="font-display text-lg font-semibold">{title}</h3>}
          {action}
        </div>
      )}
      {children}
    </div>
  );
}
