import { z } from 'zod';

export const loginSchema = z.object({
  login: z.string().min(1, 'Введите логин'),
  password: z.string().min(1, 'Введите пароль'),
});

export const registerSchema = z.object({
  login: z.string().min(3, 'Логин — минимум 3 символа').max(32),
  email: z.string().email('Некорректный email'),
  password: z.string().min(8, 'Пароль — минимум 8 символов'),
  fullName: z.string().min(2, 'Укажите ФИО'),
  phone: z.string().optional(),
  accountType: z.enum(['DRIVER', 'SPECTATOR']).default('DRIVER'),
});

export type LoginDto = z.infer<typeof loginSchema>;
export type RegisterDto = z.infer<typeof registerSchema>;
