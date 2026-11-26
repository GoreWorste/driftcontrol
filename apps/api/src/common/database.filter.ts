import { ArgumentsHost, Catch, ExceptionFilter } from '@nestjs/common';
import { Prisma } from '@prisma/client';

@Catch(Prisma.PrismaClientKnownRequestError)
export class DatabaseFilter implements ExceptionFilter {
  catch(error: Prisma.PrismaClientKnownRequestError, host: ArgumentsHost) {
    const conflict = ['P2002', 'P2003', 'P2025'].includes(error.code);
    const expected = error.code === 'P2010' && /REGISTRATION_CLOSED|CAR_NOT_OWNED|STAGE_FULL|DUPLICATE_APPLICATION|APPLICATION_NOT_FOUND|INVALID_|APPLICATION_NOT_EDITABLE/.test(String(error.meta?.message));
    const status = conflict ? 409 : expected ? 400 : 500;
    host.switchToHttp().getResponse().status(status).json({
      statusCode: status,
      message: conflict ? 'Конфликт данных: проверьте уникальность и связанные записи' : expected ? 'Операция нарушает правила регистрации или обработки заявки' : 'Ошибка базы данных',
    });
  }
}
