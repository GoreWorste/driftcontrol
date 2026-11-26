import { Module } from '@nestjs/common';
import { AuditModule } from '../audit/audit.module';
import { JudgingController } from './judging.controller';
import { JudgingService } from './judging.service';

@Module({ imports: [AuditModule], controllers: [JudgingController], providers: [JudgingService] })
export class JudgingModule {}
