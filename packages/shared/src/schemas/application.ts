import { z } from 'zod';

export const applicationStatusSchema = z.enum([
  'DRAFT', 'SUBMITTED', 'IN_REVIEW', 'APPROVED', 'REJECTED', 'NEEDS_CORRECTION',
]);

export type ApplicationStatus = z.infer<typeof applicationStatusSchema>;
