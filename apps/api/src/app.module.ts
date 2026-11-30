import { Module } from '@nestjs/common';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './auth/auth.module';
import { ChampionshipsModule } from './championships/championships.module';
import { ApplicationsModule } from './applications/applications.module';
import { DbaModule } from './dba/dba.module';
import { StagesModule } from './stages/stages.module';
import { AuditModule } from './audit/audit.module';
import { MeModule } from './me/me.module';
import { DashboardModule } from './dashboard/dashboard.module';
import { HealthController } from './health/health.controller';
import { ReportsModule } from './reports/reports.module';
import { JudgingModule } from './judging/judging.module';
import { ImportsModule } from './imports/imports.module';
import { SearchModule } from './search/search.module';
import { PublicModule } from './public/public.module';
import { TeamsModule } from './teams/teams.module';
import { DictionariesModule } from './dictionaries/dictionaries.module';
import { TicketsModule } from './tickets/tickets.module';

@Module({
  imports: [
    PrismaModule,
    AuthModule,
    ChampionshipsModule,
    StagesModule,
    ApplicationsModule,
    DbaModule,
    AuditModule,
    MeModule,
    DashboardModule,
    ReportsModule,
    JudgingModule,
    ImportsModule,
    SearchModule,
    PublicModule,
    TeamsModule,
    DictionariesModule,
    TicketsModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
