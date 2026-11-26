import { ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class DictionariesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const [carClasses, applicationStatuses] = await Promise.all([
      this.prisma.carClass.findMany({
        orderBy: [{ sortOrder: 'asc' }, { nameRu: 'asc' }],
        include: { _count: { select: { cars: true } } },
      }),
      this.prisma.applicationStatus.findMany({
        orderBy: [{ sortOrder: 'asc' }, { code: 'asc' }],
        include: { _count: { select: { applications: true } } },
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
}
