import { Module } from '@nestjs/common';
import { DbaController } from './dba.controller';
import { DbaService } from './dba.service';
import { AuditModule } from '../audit/audit.module';

@Module({
  imports: [AuditModule],
  controllers: [DbaController],
  providers: [DbaService],
})
export class DbaModule {}
