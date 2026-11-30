-- RETURNED: a paid ticket handed back at the box office; the seats go back to sale like CANCELLED ones.
ALTER TABLE "ticket_reservations" DROP CONSTRAINT "ticket_reservations_status_check";
ALTER TABLE "ticket_reservations" ADD CONSTRAINT "ticket_reservations_status_check" CHECK ("status" IN ('RESERVED', 'ISSUED', 'CANCELLED', 'RETURNED'));
