import 'reflect-metadata';
import { config } from 'dotenv';
import { resolve } from 'path';
import { NestFactory } from '@nestjs/core';
import cookieParser from 'cookie-parser';
import { AppModule } from './app.module';
import { DatabaseFilter } from './common/database.filter';
import { NestExpressApplication } from '@nestjs/platform-express';

config({ path: resolve(__dirname, '../../../.env') });

// Prisma BigInt → JSON
(BigInt.prototype as unknown as { toJSON: () => string }).toJSON = function () {
  return this.toString();
};

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, { bodyParser: false });
  app.enableShutdownHooks();
  app.useBodyParser('json', { limit: '12mb' });
  app.useBodyParser('urlencoded', { extended: true, limit: '12mb' });
  app.use(cookieParser());
  app.useGlobalFilters(new DatabaseFilter());
  app.enableCors({
    origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
    credentials: true,
  });

  const port = Number(process.env.API_PORT) || 3001;
  await app.listen(port);
  console.log(`🚀 DriftControl API: http://localhost:${port}`);
}

bootstrap();
