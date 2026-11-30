-- Tickets are bought from an account: every reservation has an owner. Earlier anonymous demo reservations are dropped; the seed recreates them with owners.
DELETE FROM "ticket_reservations";
ALTER TABLE "ticket_reservations" ADD COLUMN "user_id" BIGINT NOT NULL REFERENCES "users"("id");
CREATE INDEX "ticket_reservations_user_id_idx" ON "ticket_reservations" ("user_id");
