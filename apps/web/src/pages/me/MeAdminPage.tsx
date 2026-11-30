import { APP_ROLES, ROLE_LABELS, ROLE_PERMISSIONS, type AppRole, type Permission } from '@driftcontrol/shared';
import { PageHeader } from '../../shared/ui/PageHeader';

const objects: Record<string, string> = {
  account: 'Личная учётная запись',
  dashboard: 'Сводка по роли',
  access_matrix: 'Матрица доступа',
  public_results: 'Публичная витрина',
  championship: 'Чемпионаты',
  stage: 'Этапы',
  judge: 'Назначения судей',
  application: 'Заявки',
  driver: 'Профиль пилота',
  car: 'Автомобили',
  team: 'Команды и тренеры',
  import: 'Импорт заявок',
  score: 'Квалификационные оценки',
  result: 'Результаты',
  report: 'Отчёты и зачёт',
  dictionary: 'Справочники',
  audit: 'Бизнес-аудит',
  'dba.health': 'Состояние СУБД',
  'dba.backup': 'Резервные копии',
  'dba.maintenance': 'Обслуживание СУБД',
  'dba.performance': 'Производительность СУБД',
  'dba.sessions': 'Технические сессии',
  'dba.privileges': 'Роли PostgreSQL',
  'dba.audit': 'Технический аудит',
  'dba.breakglass': 'Аварийный доступ',
  'dba.migrations': 'Схема и миграции',
};

const actions: Record<Permission, string> = {
  'account.read_own': 'Читать свой профиль и завершать сеанс',
  'account.update_own': 'Менять свои контакты и настройки',
  'dashboard.read': 'Читать сводку в рамках своей роли',
  'access_matrix.read': 'Смотреть распределение прав',
  'public_results.read': 'Смотреть опубликованные чемпионаты, расписание и итоги без входа',
  'championship.read': 'Смотреть рабочий список чемпионатов',
  'stage.read': 'Смотреть рабочий список этапов',
  'stage.read_assigned': 'Смотреть только назначенные этапы',
  'stage.read_available': 'Смотреть открытые, опубликованные и свои этапы',
  'stage.create': 'Создавать этапы',
  'stage.update': 'Управлять регистрацией и началом этапа',
  'stage.close': 'Закрывать этапы и рассчитывать итоги',
  'stage.publish': 'Публиковать и снимать расписание',
  'judge.assign': 'Назначать судей на этап',
  'application.read': 'Смотреть рабочий реестр',
  'application.read_assigned': 'Смотреть допущенные заявки назначенных этапов',
  'application.read_own': 'Смотреть свои заявки',
  'application.create': 'Подавать свою заявку',
  'application.update_own': 'Менять комментарий к своей редактируемой заявке',
  'application.withdraw_own': 'Отзывать свою редактируемую заявку',
  'application.approve': 'Взять на проверку или допустить',
  'application.reject': 'Отклонить или отправить на исправление',
  'driver.update_own': 'Менять свой профиль пилота',
  'car.read_own': 'Смотреть свои автомобили',
  'car.write_own': 'Добавлять, менять и архивировать свои автомобили',
  'team.read': 'Смотреть команды, тренеров и состав',
  'import.manage': 'Загружать заявки из CSV',
  'score.edit_assigned': 'Выставлять свои баллы допущенным пилотам на назначенном этапе',
  'score.edit_after_close': 'Корректировать закрытый протокол с указанием причины',
  'result.read_own': 'Смотреть свои результаты',
  'result.publish': 'Публиковать итоговые протоколы',
  'report.read': 'Смотреть управленческие отчёты и зачёт',
  'dictionary.manage': 'Смотреть справочники и редактировать классы авто и трассы',
  'audit.read': 'Читать журнал бизнес-событий',
  'ticket.manage': 'Вести брони зрителей и выдачу билетов в кассе',
  'ticket.book_own': 'Бронировать и возвращать свои билеты зрителя',
  'dba.health.read': 'Смотреть техническое состояние, партиции и репликацию',
  'dba.backup.manage': 'Создавать копии и проверять восстановление',
  'dba.maintenance.manage': 'Выполнять разрешённое обслуживание',
  'dba.performance.read': 'Смотреть показатели производительности',
  'dba.sessions.manage': 'Выполнять разрешённые операции с сессиями',
  'dba.privileges.read': 'Смотреть роли и выданные права',
  'dba.audit.read': 'Читать технические события',
  'dba.breakglass.manage': 'Запрашивать или согласовывать аварийный доступ',
  'dba.migrations.read': 'Смотреть состояние миграций',
};

function matrix(role: AppRole) {
  const entries = new Map<string, string[]>();
  for (const permission of ROLE_PERMISSIONS[role]) {
    const key = permission.slice(0, permission.lastIndexOf('.'));
    const list = entries.get(key) ?? [];
    list.push(actions[permission]);
    entries.set(key, list);
  }
  return [...entries];
}

export function MeAdminPage() {
  return (
    <div className="space-y-5">
      <PageHeader title="Роли и полномочия" subtitle="Матрица доступа приложения DriftControl" />
      <p className="text-sm text-muted">Каждая рабочая учётная запись имеет одну роль. API сверяет роль с базой и проверяет разрешение и область данных. Гость открывает публичную витрину без входа.</p>
      <div className="glass overflow-x-auto rounded-xl border border-[var(--border)]">
        <table className="w-full min-w-[34rem] border-collapse text-left text-sm">
          <thead className="bg-asphalt">
            <tr><th scope="col" className="p-3">Роль</th><th scope="col" className="p-3">Объект</th><th scope="col" className="p-3">Действия</th></tr>
          </thead>
          {Object.values(APP_ROLES).map((role) => {
            const rows = matrix(role);
            return (
              <tbody key={role} className="border-t-2 border-[var(--border)]">
                {rows.map(([object, labels], index) => (
                  <tr key={object} className="border-t border-[var(--border)] align-top">
                    {index === 0 && <th scope="rowgroup" rowSpan={rows.length} className="bg-asphalt/40 p-3 font-semibold">{ROLE_LABELS[role]}</th>}
                    <th scope="row" className="p-3 font-medium">{objects[object] ?? object}</th>
                    <td className="p-3 text-muted">{labels.join('. ')}.</td>
                  </tr>
                ))}
              </tbody>
            );
          })}
        </table>
      </div>
    </div>
  );
}
