import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import type { AppRole } from '@driftcontrol/shared';

@Injectable()
export class MeService {
  constructor(private prisma: PrismaService) {}

  private async loadUser(userId: bigint) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        roles: { include: { role: true } },
        settings: true,
        driver: {
          include: {
            teamMembers: {
              where: { leftAt: null },
              include: { team: true },
            },
          },
        },
      },
    });
    if (!user || !user.isActive || user.archivedAt) {
      throw new NotFoundException({ code: 'NOT_FOUND', message: 'Пользователь не найден' });
    }
    return user;
  }

  private rolesOf(user: { roles: { role: { code: string } }[] }): AppRole[] {
    return user.roles.map((r) => r.role.code as AppRole);
  }

  private serializeSettings(settings: {
    theme: string;
    locale: string;
    dateFormat: string;
    pageSize: number;
    defaultFilters: unknown;
  } | null) {
    if (!settings) return null;
    return {
      theme: settings.theme,
      locale: settings.locale,
      dateFormat: settings.dateFormat,
      pageSize: settings.pageSize,
      defaultFilters: settings.defaultFilters,
    };
  }

  private serializeDriver(driver: {
    id: bigint;
    firstName: string;
    lastName: string;
    birthDate: Date | null;
    licenseNo: string | null;
    city: string | null;
    experienceYears: number | null;
    isProfileComplete: boolean;
    teamMembers: { team: { id: bigint; name: string; city: string | null } }[];
  } | null) {
    if (!driver) return null;
    const team = driver.teamMembers[0]?.team;
    return {
      id: driver.id.toString(),
      firstName: driver.firstName,
      lastName: driver.lastName,
      birthDate: driver.birthDate?.toISOString().slice(0, 10) ?? null,
      licenseNo: driver.licenseNo,
      city: driver.city,
      experienceYears: driver.experienceYears,
      isProfileComplete: driver.isProfileComplete,
      team: team ? { id: team.id.toString(), name: team.name, city: team.city } : null,
    };
  }

  async getProfile(userId: bigint) {
    const user = await this.loadUser(userId);
    return {
      id: user.id.toString(),
      login: user.login,
      email: user.email,
      fullName: user.fullName,
      phone: user.phone,
      roles: this.rolesOf(user),
      lastLoginAt: user.lastLoginAt,
      settings: this.serializeSettings(user.settings),
      driver: this.serializeDriver(user.driver),
    };
  }

  async updateProfile(userId: bigint, data: { fullName?: string; phone?: string; email?: string }) {
    const user = await this.prisma.user.update({
      where: { id: userId },
      data: {
        ...(data.fullName !== undefined && { fullName: data.fullName }),
        ...(data.phone !== undefined && { phone: data.phone || null }),
        ...(data.email !== undefined && { email: data.email }),
      },
      include: {
        roles: { include: { role: true } },
        settings: true,
        driver: { include: { teamMembers: { where: { leftAt: null }, include: { team: true } } } },
      },
    });
    return {
      id: user.id.toString(),
      login: user.login,
      email: user.email,
      fullName: user.fullName,
      phone: user.phone,
      roles: this.rolesOf(user),
      settings: this.serializeSettings(user.settings),
      driver: this.serializeDriver(user.driver),
    };
  }

  async updateSettings(
    userId: bigint,
    data: { theme?: string; locale?: string; dateFormat?: string; pageSize?: number },
  ) {
    const settings = await this.prisma.userSettings.upsert({
      where: { userId },
      update: data,
      create: { userId, ...data },
    });
    return this.serializeSettings(settings);
  }

  async updateDriver(
    userId: bigint,
    data: {
      firstName?: string;
      lastName?: string;
      birthDate?: string;
      licenseNo?: string;
      city?: string;
      experienceYears?: number;
    },
  ) {
    const user = await this.loadUser(userId);
    if (!user.driver) {
      throw new ForbiddenException({ code: 'FORBIDDEN', message: 'Профиль пилота не привязан' });
    }

    const complete =
      (data.firstName ?? user.driver.firstName) &&
      (data.lastName ?? user.driver.lastName) &&
      (data.licenseNo ?? user.driver.licenseNo) &&
      (data.city ?? user.driver.city);

    const driver = await this.prisma.driver.update({
      where: { id: user.driver.id },
      data: {
        ...(data.firstName !== undefined && { firstName: data.firstName }),
        ...(data.lastName !== undefined && { lastName: data.lastName }),
        ...(data.birthDate !== undefined && { birthDate: data.birthDate ? new Date(data.birthDate) : null }),
        ...(data.licenseNo !== undefined && { licenseNo: data.licenseNo || null }),
        ...(data.city !== undefined && { city: data.city || null }),
        ...(data.experienceYears !== undefined && { experienceYears: data.experienceYears }),
        isProfileComplete: Boolean(complete),
      },
      include: { teamMembers: { where: { leftAt: null }, include: { team: true } } },
    });

    return this.serializeDriver(driver);
  }

  async getCars(userId: bigint) {
    const user = await this.loadUser(userId);
    if (!user.driver) return { items: [] };

    const cars = await this.prisma.car.findMany({
      where: { ownerDriverId: user.driver.id, archivedAt: null },
      include: { carClass: true },
      orderBy: { updatedAt: 'desc' },
    });

    return {
      items: cars.map((c) => ({
        id: c.id.toString(),
        make: c.make,
        model: c.model,
        year: c.year,
        vin: c.vin,
        carClass: c.carClass.nameRu,
      })),
    };
  }

  async getApplications(userId: bigint, page = 1, size = 25) {
    const user = await this.loadUser(userId);
    const roles = this.rolesOf(user);
    const isOrganizer = roles.some((role) => ['CHIEF_ORGANIZER', 'ORGANIZER'].includes(role));
    const isJudge = !isOrganizer && roles.includes('JUDGE');
    const isDriver = !isOrganizer && !isJudge && roles.includes('DRIVER');

    const where: Record<string, unknown> = { archivedAt: null };
    if (isJudge) {
      where.stage = { judgeAssignments: { some: { judgeUserId: userId } } };
      where.status = { code: 'APPROVED' };
    } else if (!isOrganizer) {
      where.driverId = user.driver?.id ?? -1n;
    }

    const take = Math.min(size, 100);
    const [items, total] = await Promise.all([
      this.prisma.application.findMany({
        where,
        include: {
          driver: true,
          car: true,
          status: true,
          stage: { include: { track: true, championship: true } },
        },
        orderBy: { submittedAt: 'desc' },
        skip: (page - 1) * take,
        take,
      }),
      this.prisma.application.count({ where }),
    ]);

    return {
      items: items.map((a) => ({
        id: a.id.toString(),
        carNumber: a.carNumber,
        driver: `${a.driver.firstName} ${a.driver.lastName}`,
        car: `${a.car.make} ${a.car.model}`,
        status: a.status.code,
        statusName: a.status.nameRu,
        stage: a.stage.name,
        championship: a.stage.championship.name,
        track: a.stage.track.city,
        submittedAt: a.submittedAt,
        decidedAt: a.decidedAt,
        isOwn: user.driver ? a.driverId === user.driver.id : false,
      })),
      total,
      page,
      size: take,
      scope: isDriver ? 'own' : isJudge ? 'assigned' : isOrganizer ? 'all' : 'none',
    };
  }

  async getResults(userId: bigint) {
    const user = await this.loadUser(userId);
    if (!user.driver) {
      return { stageResults: [], standings: [] };
    }

    const [stageResults, standings] = await Promise.all([
      this.prisma.stageResult.findMany({
        where: { application: { driverId: user.driver.id } },
        include: {
          stage: { include: { championship: true, track: true } },
          application: true,
        },
        orderBy: { calculatedAt: 'desc' },
        take: 50,
      }),
      this.prisma.championshipStanding.findMany({
        where: { driverId: user.driver.id },
        include: { championship: true },
        orderBy: { position: 'asc' },
      }),
    ]);

    return {
      stageResults: stageResults.map((r) => ({
        id: r.id.toString(),
        stage: r.stage.name,
        championship: r.stage.championship.name,
        track: r.stage.track.city,
        carNumber: r.application.carNumber,
        qualificationTotal: r.qualificationTotal ? Number(r.qualificationTotal) : null,
        qualificationRank: r.qualificationRank,
        finalPlace: r.finalPlace,
        pointsAwarded: r.pointsAwarded ? Number(r.pointsAwarded) : null,
        isFinal: r.isFinal,
      })),
      standings: standings.map((s) => ({
        championship: s.championship.name,
        totalPoints: Number(s.totalPoints),
        stagesCounted: s.stagesCounted,
        position: s.position,
      })),
    };
  }

  async getCabinet(userId: bigint) {
    const user = await this.loadUser(userId);
    const roles = this.rolesOf(user);
    const primaryRole = roles[0] ?? 'GUEST';

    const base = {
      roles,
      primaryRole,
      lastLoginAt: user.lastLoginAt,
      profileComplete: user.driver?.isProfileComplete ?? true,
    };

    if (roles.includes('DBA')) {
      const [backups, jobs] = await Promise.all([
        this.prisma.dbaBackup.count(),
        this.prisma.dbaMaintenanceJob.count({ where: { status: 'SUCCESS' } }),
      ]);
      return {
        ...base,
        kind: 'dba',
        stats: { backups, maintenanceJobs: jobs },
        links: [
          { to: '/dba', label: 'Здоровье БД' },
          { to: '/dba/backups', label: 'Резервные копии' },
          { to: '/me/settings', label: 'Личные настройки' },
        ],
      };
    }

    if (roles.includes('CHIEF_ORGANIZER') || roles.includes('ORGANIZER')) {
      const [pending, openStages, championships] = await Promise.all([
        this.prisma.application.count({
          where: { archivedAt: null, status: { code: { in: ['SUBMITTED', 'IN_REVIEW'] } } },
        }),
        this.prisma.stage.count({ where: { archivedAt: null, status: 'REGISTRATION_OPEN' } }),
        this.prisma.championship.count({ where: { archivedAt: null } }),
      ]);
      const links = [
        { to: '/applications', label: 'Реестр заявок' },
        { to: '/stages', label: 'Этапы' },
        { to: '/me/work', label: 'Рабочая область' },
      ];
      if (roles.includes('CHIEF_ORGANIZER')) {
        links.push({ to: '/me/admin', label: 'Администрирование' });
      }
      return {
        ...base,
        kind: 'organizer',
        stats: { pendingApplications: pending, openRegistrations: openStages, championships },
        links,
      };
    }

    if (roles.includes('JUDGE')) {
      const assignmentScope = { judgeAssignments: { some: { judgeUserId: userId } } };
      const [stages, applications] = await Promise.all([
        this.prisma.stage.count({
          where: { archivedAt: null, status: { in: ['IN_PROGRESS', 'COMPLETED', 'PUBLISHED'] }, ...assignmentScope },
        }),
        this.prisma.application.count({
          where: { archivedAt: null, status: { code: 'APPROVED' }, stage: assignmentScope },
        }),
      ]);
      return {
        ...base,
        kind: 'judge',
        stats: { activeStages: stages, approvedApplications: applications },
        links: [
          { to: '/stages', label: 'Этапы' },
          { to: '/me/judging', label: 'Судейство' },
        ],
      };
    }

    if (roles.includes('DRIVER')) {
      const driverId = user.driver?.id;
      const [apps, cars, bestResult, standing] = await Promise.all([
        driverId
          ? this.prisma.application.count({ where: { driverId, archivedAt: null } })
          : 0,
        driverId
          ? this.prisma.car.count({ where: { ownerDriverId: driverId, archivedAt: null } })
          : 0,
        driverId
          ? this.prisma.stageResult.findFirst({
              where: { application: { driverId }, finalPlace: { not: null } },
              orderBy: { finalPlace: 'asc' },
            })
          : null,
        driverId
          ? this.prisma.championshipStanding.findFirst({
              where: { driverId },
              orderBy: { position: 'asc' },
            })
          : null,
      ]);
      return {
        ...base,
        kind: 'driver',
        stats: {
          applications: apps,
          cars,
          bestPlace: bestResult?.finalPlace ?? null,
          championshipPosition: standing?.position ?? null,
        },
        links: [
          { to: '/me/profile', label: 'Профиль пилота' },
          { to: '/me/cars', label: 'Автомобили' },
          { to: '/me/applications', label: 'Мои заявки' },
          { to: '/me/results', label: 'Результаты' },
        ],
      };
    }

    return {
      ...base,
      kind: 'guest',
      stats: {},
      links: [{ to: '/stages', label: 'Этапы' }],
    };
  }
}
