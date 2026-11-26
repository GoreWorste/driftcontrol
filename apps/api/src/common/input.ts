import { BadRequestException } from '@nestjs/common';

export function idValue(value: string): bigint {
  if (!/^[1-9]\d{0,17}$/.test(value)) throw new BadRequestException('Некорректный идентификатор');
  return BigInt(value);
}

export function pageValue(value: string | undefined, fallback: number, max = 100000): number {
  if (value === undefined) return fallback;
  const n = Number(value);
  if (!Number.isInteger(n) || n < 1 || n > max) throw new BadRequestException('Некорректная пагинация');
  return n;
}
