import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { PermissionsGuard } from './permissions.guard';
import { JwtAuthGuard } from './jwt-auth.guard';
import { AuditModule } from '../audit/audit.module';
import { randomBytes } from 'node:crypto';

@Global()
@Module({
  imports: [
    JwtModule.registerAsync({ useFactory: () => {
      const configuredSecret = process.env.JWT_SECRET?.trim();
      const validSecret = configuredSecret && configuredSecret.length >= 32 &&
        configuredSecret !== 'change-me-in-production-use-long-random-string';
      if (process.env.NODE_ENV === 'production' && !validSecret) {
        throw new Error('Задайте уникальный JWT_SECRET длиной минимум 32 символа');
      }
      return {
        secret: validSecret ? configuredSecret : randomBytes(32).toString('hex'),
        signOptions: { algorithm: 'HS256', expiresIn: process.env.JWT_ACCESS_EXPIRES || '15m' },
      };
    } }),
    AuditModule,
  ],
  controllers: [AuthController],
  providers: [AuthService, PermissionsGuard, JwtAuthGuard],
  exports: [AuthService, JwtModule, PermissionsGuard, JwtAuthGuard],
})
export class AuthModule {}
