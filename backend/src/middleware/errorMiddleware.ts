import { NextFunction, Request, Response } from 'express';

export function errorMiddleware(
  err: Error,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  const statusCode = err.message === 'CARD_NOT_FOUND' ? 404 : 500;
  res.status(statusCode).json({
    error: {
      code: statusCode === 404 ? 'NOT_FOUND' : 'INTERNAL_SERVER_ERROR',
      message:
        statusCode === 404
          ? 'Recurso no encontrado.'
          : 'Ocurrió un error interno en el servidor.',
    },
  });
}
