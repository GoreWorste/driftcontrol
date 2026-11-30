export const CHART_COLORS = ['#FF5A45', '#FF8A65', '#E2A03F', '#12A150', '#6B7280', '#818CF8', '#34D399'];

export const STATUS_LABELS: Record<string, string> = {
  DRAFT: 'Черновик',
  RESERVED: 'Забронирован',
  ISSUED: 'Выдан в кассе',
  CANCELLED: 'Отменён',
  RETURNED: 'Возвращён',
  SUBMITTED: 'Подана',
  IN_REVIEW: 'На проверке',
  APPROVED: 'Одобрена',
  REJECTED: 'Отклонена',
  NEEDS_CORRECTION: 'Исправления',
  REGISTRATION_OPEN: 'Регистрация',
  REGISTRATION_CLOSED: 'Закрыта',
  IN_PROGRESS: 'В процессе',
  COMPLETED: 'Завершён',
  PUBLISHED: 'Опубликован',
  SUCCESS: 'Успешно',
  FAILED: 'Ошибка',
  RUNNING: 'Выполняется',
  PENDING: 'Ожидает',
  ACTIVE: 'Активен',
  EXPIRED: 'Истёк',
  DENIED: 'Отклонён',
  READY: 'Готов',
  QUEUED: 'В очереди',
  INVALID: 'С ошибками',
};

export function toChartData(record: Record<string, number>, labelMap?: Record<string, string>) {
  return Object.entries(record).map(([key, value]) => ({
    name: labelMap?.[key] ?? STATUS_LABELS[key] ?? key,
    value,
    key,
  }));
}
