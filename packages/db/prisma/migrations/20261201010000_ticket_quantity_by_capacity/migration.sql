-- One reservation may take any number of the remaining seats; the per-stage capacity (300) is enforced by the API under a stage row lock.
ALTER TABLE "ticket_reservations" DROP CONSTRAINT "ticket_reservations_quantity_check";
ALTER TABLE "ticket_reservations" ADD CONSTRAINT "ticket_reservations_quantity_check" CHECK ("quantity" BETWEEN 1 AND 300);
