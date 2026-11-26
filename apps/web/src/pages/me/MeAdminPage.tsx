import { Link } from 'react-router-dom';
import { APP_ROLES, ROLE_LABELS, ROLE_PERMISSIONS, type AppRole } from '@driftcontrol/shared';
import { PageHeader } from '../../shared/ui/PageHeader';

const roleDescriptions: Record<AppRole, { contour: string; scope: string; limits: string }> = {
  DBA: {
    contour: 'Инфраструктурный',
    scope: 'Роли и привилегии СУБД, схема и миграции, резервные копии, восстановление, мониторинг, обслуживание и break-glass по регламенту с подтверждением вторым АБД.',
    limits: 'Нет чтения и изменения бизнес-строк заявок, оценок и результатов; нельзя удалять аудит.',
  },
  CHIEF_ORGANIZER: {
    contour: 'Бизнес',
    scope: 'Справочники, фиксация и корректировка результатов, закрытие этапов, отчёты.',
    limits: 'Нет административных полномочий в СУБД и прав резервного копирования.',
  },
  ORGANIZER: {
    contour: 'Бизнес',
    scope: 'Создание и ведение этапов, обработка заявок, допуск участников, публикация расписания.',
    limits: 'Нет управления СУБД и права изменять оценки судей.',
  },
  JUDGE: {
    contour: 'Бизнес',
    scope: 'Выставление оценок по назначенным заездам.',
    limits: 'Нельзя просматривать или оценивать заезды, на которые судья не назначен.',
  },
  DRIVER: {
    contour: 'Бизнес',
    scope: 'Собственный профиль, автомобили, заявки и личные результаты.',
    limits: 'Нельзя просматривать чужие заявки и оценки; дашборд содержит только личные результаты.',
  },
  GUEST: {
    contour: 'Публичный',
    scope: 'Опубликованные чемпионаты, этапы и итоги на витрине без входа.',
    limits: 'Все операции, требующие авторизации.',
  },
};

const permissionLabels: Record<string, string> = {
  'championship.read': 'Просмотр чемпионатов',
  'championship.create': 'Создание чемпионатов',
  'championship.update': 'Изменение чемпионатов',
  'stage.read': 'Просмотр этапов',
  'stage.create': 'Создание этапов',
  'stage.update': 'Изменение этапов',
  'stage.close': 'Закрытие этапов',
  'stage.publish': 'Публикация расписания',
  'judge.assign': 'Назначение судей',
  'application.read': 'Просмотр заявок в рамках роли',
  'application.create': 'Подача собственных заявок',
  'application.approve': 'Допуск участников',
  'application.reject': 'Отклонение заявок',
  'team.read': 'Просмотр команд, тренеров и состава',
  'import.manage': 'Импорт заявок',
  'score.edit': 'Оценка назначенных заездов',
  'score.edit_after_close': 'Корректировка результата с причиной',
  'result.recalculate': 'Пересчёт итогов соревнования',
  'report.read': 'Просмотр отчётов',
  'dictionary.manage': 'Работа со справочниками',
  'audit.read': 'Чтение журнала бизнес-аудита',
  'dba.health.read': 'Мониторинг состояния БД',
  'dba.backup.manage': 'Резервное копирование и восстановление',
  'dba.maintenance.manage': 'Обслуживание БД',
  'dba.performance.read': 'Просмотр технической производительности',
  'dba.sessions.manage': 'Управление техническими сессиями',
  'dba.privileges.read': 'Просмотр привилегий СУБД',
  'dba.audit.read': 'Чтение технического аудита',
  'dba.breakglass.manage': 'Запрос/согласование аварийного доступа',
  'dba.migrations.read': 'Просмотр миграций',
};

export function MeAdminPage() {
  const roles = Object.values(APP_ROLES) as AppRole[];
  return (
    <div className="space-y-6">
      <PageHeader title="Роли и полномочия" subtitle="Матрица доступа сайта DriftControl" />
      <div className="rounded-2xl border border-[var(--border)] bg-asphalt/50 p-4 text-sm text-muted">
        Проверка выполняется сервером API. Пункты меню скрывают недоступные разделы для удобства, но не заменяют серверные ограничения. В приложении используются шесть заданных ролей; тренер — сущность команды, а не роль пользователя.
      </div>

      <div className="grid gap-4 xl:grid-cols-2">
        {roles.map((role) => {
          const details = roleDescriptions[role];
          const permissions = ROLE_PERMISSIONS[role];
          return (
            <article key={role} className="glass-card p-5">
              <div className="flex flex-wrap items-start justify-between gap-2">
                <div>
                  <p className="text-xs uppercase tracking-wider text-brand">{details.contour}</p>
                  <h2 className="mt-1 font-display text-xl font-semibold">{ROLE_LABELS[role]}</h2>
                </div>
                <code className="rounded bg-asphalt px-2 py-1 text-xs text-muted">{role}</code>
              </div>
              <p className="mt-4 text-sm">{details.scope}</p>
              <p className="mt-2 text-sm text-muted"><b>Ограничения:</b> {details.limits}</p>
              {permissions.length > 0 ? (
                <ul className="mt-4 grid gap-2 sm:grid-cols-2">
                  {permissions.map((permission) => (
                    <li key={permission} className="rounded-lg border border-[var(--border)] bg-asphalt/30 px-3 py-2 text-xs">
                      {permissionLabels[permission] ?? permission}
                    </li>
                  ))}
                </ul>
              ) : (
                <p className="mt-4 rounded-lg border border-[var(--border)] bg-asphalt/30 px-3 py-2 text-xs text-muted">
                  Нет полномочий закрытого API. Публичная витрина доступна без учётной записи.
                </p>
              )}
            </article>
          );
        })}
      </div>
      <div className="flex flex-wrap gap-4 text-sm">
        <Link to="/dictionaries" className="text-brand hover:underline">Открыть справочники</Link>
        <Link to="/teams" className="text-brand hover:underline">Связи команд, тренеров и пилотов</Link>
      </div>
    </div>
  );
}
