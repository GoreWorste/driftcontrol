import { z } from 'zod';

export const championshipSchema = z.object({
  name: z.string().min(1),
  seasonId: z.number().int().positive(),
  description: z.string().optional(),
});

export type ChampionshipDto = z.infer<typeof championshipSchema>;
