const STATUS_COLORS: Record<string, string> = {
  DRAFT: 'bg-muted/20 text-muted',
  SUBMITTED: 'bg-warning/20 text-warning',
  IN_REVIEW: 'bg-warning/20 text-warning',
  APPROVED: 'bg-success/20 text-success',
  REJECTED: 'bg-danger/20 text-danger',
  NEEDS_CORRECTION: 'bg-brand/20 text-brand',
  REGISTRATION_OPEN: 'bg-success/20 text-success',
  COMPLETED: 'bg-muted/20 text-muted',
  PUBLISHED: 'bg-brand/20 text-brand',
  healthy: 'bg-success/20 text-success',
  warning: 'bg-warning/20 text-warning',
  danger: 'bg-danger/20 text-danger',
};

export function Badge({ status, children }: { status: string; children?: React.ReactNode }) {
  const color = STATUS_COLORS[status] || 'bg-muted/20 text-muted';
  return (
    <span className={`inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium transition-all duration-300 ${color}`}>
      {children || status}
    </span>
  );
}
