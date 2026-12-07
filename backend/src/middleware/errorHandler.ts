import type { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';

import { AppError } from '../utils/errors.js';

export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction,
): void {
  if (err instanceof AppError) {
    res.status(err.statusCode).json({
      error: err.message,
      code: err.code ?? 'APP_ERROR',
    });
    return;
  }

  if (err instanceof ZodError) {
    const first = err.issues[0]?.message ?? 'Input tidak valid.';
    res.status(400).json({
      error: first,
      code: 'VALIDATION_ERROR',
      details: err.issues,
    });
    return;
  }

  console.error('[velo-backend] Unhandled error:', err);
  res.status(500).json({
    error: 'Terjadi kesalahan pada server.',
    code: 'INTERNAL_ERROR',
  });
}
