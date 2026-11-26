import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { PermissionsGuard } from './permissions.guard';
import { JwtAuthGuard } from './jwt-auth.guard';
import { AuditModule } from '../audit/audit.module';

@Global()
@Module({
  imports: [
    JwtModule.registerAsync({ useFactory: () => {
      if (process.env.NODE_ENV === 'production' && (!process.env.JWT_SECRET || process.env.JWT_SECRET.length < 32)) {
        throw new Error('JWT_SECRET должен содержать минимум 32 символа');
      }
      return { secret: process.env.JWT_SECRET || 'dev-secret-change-in-production',
        signOptions: { expiresIn: process.env.JWT_ACCESS_EXPIRES || '15m' } };
    } }),
    AuditModule,
  ],
  controllers: [AuthController],
  providers: [AuthService, PermissionsGuard, JwtAuthGuard],
  exports: [AuthService, JwtModule, PermissionsGuard, JwtAuthGuard],
})
export class AuthModule {}
