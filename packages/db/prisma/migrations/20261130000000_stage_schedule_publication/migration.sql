ALTER TABLE "stages"
ADD COLUMN "schedule_published_at" TIMESTAMP(3);

UPDATE "stages"
SET "schedule_published_at" = "updated_at"
WHERE "status" = 'PUBLISHED';
