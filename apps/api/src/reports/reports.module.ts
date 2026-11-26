import { Controller, Get, Module, ServiceUnavailableException, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { PermissionsGuard } from '../auth/permissions.guard';
import { RequirePermission } from '../auth/require-permission.decorator';

@Controller('reports')
@UseGuards(JwtAuthGuard, PermissionsGuard)
export class ReportsController {
  @Get('summary')
  @RequirePermission('report.read')
  async summary() {
    try {
      const response = await fetch(`${process.env.REPORTS_URL || 'http://127.0.0.1:3002'}/summary`, {
        headers: { authorization: `Bearer ${process.env.REPORTS_TOKEN || 'local-reports-token'}` },
        signal: AbortSignal.timeout(3000),
      });
      if (!response.ok) throw new Error('Reports unavailable');
      return await response.json();
    } catch { throw new ServiceUnavailableException('Сервис отчётности временно недоступен'); }
  }
}

@Module({ controllers: [ReportsController] })
export class ReportsModule {}
