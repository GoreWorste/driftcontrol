import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

export interface TrackInput {
  name: string;
  city: string;
  address?: string | null;
  lengthM?: number | null;
  surface?: string | null;
}

function trackFields(track: TrackInput) {
  return {
    name: track.name, city: track.city, address: track.address ?? null,
    lengthM: track.lengthM ?? null, surface: track.surface ?? null,
  };
}

@Injectable()
export class DictionariesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const [carClasses, applicationStatuses, tracks] = await Promise.all([
      this.prisma.carClass.findMany({
        orderBy: [{ sortOrder: 'asc' }, { nameRu: 'asc' }],
        include: { _count: { select: { cars: true } } },
      }),
      this.prisma.applicationStatus.findMany({
        orderBy: [{ sortOrder: 'asc' }, { code: 'asc' }],
        include: { _count: { select: { applications: true } } },
      }),
      this.prisma.track.findMany({
        where: { archivedAt: null },
        orderBy: [{ city: 'asc' }, { name: 'asc' }, { id: 'asc' }],
        include: { _count: { select: { stages: true } } },
      }),
    ]);
    return {
      carClasses: carClasses.map((item) => ({
        id: item.id.toString(), code: item.code, nameRu: item.nameRu, nameEn: item.nameEn,
        sortOrder: item.sortOrder, isActive: item.isActive, carsCount: item._count.cars,
      })),
      applicationStatuses: applicationStatuses.map((item) => ({
        id: item.id.toString(), code: item.code, nameRu: item.nameRu,
        isActive: item.isActive, applicationsCount: item._count.applications,
      })),
      tracks: tracks.map((track) => ({ id: track.id.toString(), ...trackFields(track), stagesCount: track._count.stages })),
    };
  }

  async createCarClass(input: { code: string; nameRu: string; nameEn: string | null }) {
    if (await this.prisma.carClass.findUnique({ where: { code: input.code }, select: { id: true } })) {
      throw new ConflictException('Класс автомобиля с таким кодом уже существует');
    }
    const created = await this.prisma.carClass.create({ data: input });
    return { id: created.id.toString(), code: created.code, nameRu: created.nameRu, isActive: created.isActive, carsCount: 0 };
  }

  async updateCarClass(id: bigint, input: { nameRu?: string; isActive?: boolean }) {
    const exists = await this.prisma.carClass.findUnique({ where: { id }, select: { id: true } });
    if (!exists) throw new NotFoundException('Класс автомобиля не найден');
    const updated = await this.prisma.carClass.update({ where: { id }, data: input, include: { _count: { select: { cars: true } } } });
    return {
      id: updated.id.toString(), code: updated.code, nameRu: updated.nameRu,
      isActive: updated.isActive, carsCount: updated._count.cars,
    };
  }

  createTrack(actorId: bigint, input: TrackInput) {
    return this.prisma.$transaction(async (tx) => {
      const track = await tx.track.create({ data: input });
      await tx.auditLog.create({
        data: { actorId, action: 'dictionary.track.create', objectType: 'track', objectId: track.id, after: trackFields(track) },
      });
      return { id: track.id.toString(), ...trackFields(track), stagesCount: 0 };
    });
  }

  updateTrack(actorId: bigint, id: bigint, input: Partial<TrackInput>) {
    return this.prisma.$transaction(async (tx) => {
      const [locked] = await tx.$queryRaw<{ id: bigint }[]>`
        SELECT id FROM public.tracks WHERE id = ${id} AND archived_at IS NULL FOR UPDATE
      `;
      if (!locked) throw new NotFoundException('Трасса не найдена');
      const previous = await tx.track.findUniqueOrThrow({ where: { id } });
      const track = await tx.track.update({ where: { id }, data: input, include: { _count: { select: { stages: true } } } });
      await tx.auditLog.create({
        data: {
          actorId, action: 'dictionary.track.update', objectType: 'track', objectId: id,
          before: trackFields(previous), after: trackFields(track),
        },
      });
      return { id: track.id.toString(), ...trackFields(track), stagesCount: track._count.stages };
    });
  }
}
