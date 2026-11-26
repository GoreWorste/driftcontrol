CREATE TABLE "coaches" (
    "id" BIGSERIAL NOT NULL,
    "full_name" TEXT NOT NULL,
    "phone" TEXT,
    "email" TEXT,
    "experience_years" INTEGER,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "coaches_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "coaches_email_key" ON "coaches"("email");

ALTER TABLE "teams" ADD COLUMN "coach_id" BIGINT;

DO $$
DECLARE
    team_row RECORD;
    new_coach_id BIGINT;
BEGIN
    FOR team_row IN SELECT "id", "name" FROM "teams" ORDER BY "id" LOOP
        INSERT INTO "coaches" ("full_name", "created_at", "updated_at")
        VALUES ('Тренер команды «' || team_row."name" || '»', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
        RETURNING "id" INTO new_coach_id;
        UPDATE "teams" SET "coach_id" = new_coach_id WHERE "id" = team_row."id";
    END LOOP;
END $$;

ALTER TABLE "teams" ALTER COLUMN "coach_id" SET NOT NULL;
CREATE UNIQUE INDEX "teams_coach_id_key" ON "teams"("coach_id");
ALTER TABLE "teams" ADD CONSTRAINT "teams_coach_id_fkey"
  FOREIGN KEY ("coach_id") REFERENCES "coaches"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Удаляем устаревшую роль приложения ANALYST. Старые демо-учётные записи
-- понижаются до GUEST; встроенный демо-пользователь analyst отключается.
DO $$
DECLARE
    old_role_id BIGINT;
    guest_role_id BIGINT;
BEGIN
    SELECT "id" INTO old_role_id FROM "roles" WHERE "code" = 'ANALYST';
    SELECT "id" INTO guest_role_id FROM "roles" WHERE "code" = 'GUEST';
    IF old_role_id IS NOT NULL THEN
        IF guest_role_id IS NOT NULL THEN
            UPDATE "user_roles" ur
            SET "role_id" = guest_role_id
            WHERE ur."role_id" = old_role_id
              AND NOT EXISTS (
                SELECT 1 FROM "user_roles" existing
                WHERE existing."user_id" = ur."user_id" AND existing."role_id" = guest_role_id
              );
        END IF;
        DELETE FROM "user_roles" WHERE "role_id" = old_role_id;
        DELETE FROM "role_permissions" WHERE "role_id" = old_role_id;
        DELETE FROM "roles" WHERE "id" = old_role_id;
    END IF;
END $$;

UPDATE "users" SET "is_active" = false
WHERE "login" = 'analyst' AND "email" = 'analyst@driftcontrol.local';
