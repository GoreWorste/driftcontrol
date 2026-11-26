import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class TeamsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll() {
    const teams = await this.prisma.team.findMany({
      where: { archivedAt: null },
      include: {
        coach: true,
        members: {
          where: { leftAt: null },
          include: { driver: true },
          orderBy: { joinedAt: 'asc' },
        },
      },
      orderBy: { name: 'asc' },
    });

    return teams.map((team) => ({
      id: team.id.toString(),
      name: team.name,
      city: team.city,
      foundedYear: team.foundedYear,
      coach: {
        id: team.coach.id.toString(),
        fullName: team.coach.fullName,
        experienceYears: team.coach.experienceYears,
      },
      members: team.members.map(({ driver, role, joinedAt }) => ({
        id: driver.id.toString(),
        name: `${driver.firstName} ${driver.lastName}`,
        licenseNo: driver.licenseNo,
        role,
        joinedAt,
      })),
    }));
  }
}
