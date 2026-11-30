-- Бронь зрительских билетов: оформляется гостем без входа, оплачивается и выдаётся в кассе.
CREATE TABLE "ticket_reservations" (
  "id" BIGSERIAL PRIMARY KEY,
  "code" VARCHAR(12) NOT NULL UNIQUE,
  "stage_id" BIGINT NOT NULL REFERENCES "stages"("id"),
  "full_name" VARCHAR(120) NOT NULL CHECK (char_length(trim("full_name")) >= 2),
  "phone" VARCHAR(16) NOT NULL CHECK ("phone" ~ '^\+7[0-9]{10}$'),
  "quantity" SMALLINT NOT NULL CHECK ("quantity" BETWEEN 1 AND 6),
  "ticket_type" VARCHAR(16) NOT NULL DEFAULT 'STANDARD' CHECK ("ticket_type" IN ('STANDARD', 'PADDOCK')),
  "status" VARCHAR(16) NOT NULL DEFAULT 'RESERVED' CHECK ("status" IN ('RESERVED', 'ISSUED', 'CANCELLED')),
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "issued_at" TIMESTAMP(3),
  "issued_by" BIGINT REFERENCES "users"("id")
);

CREATE INDEX "ticket_reservations_stage_id_status_idx" ON "ticket_reservations" ("stage_id", "status");
CREATE INDEX "ticket_reservations_phone_idx" ON "ticket_reservations" ("phone");
