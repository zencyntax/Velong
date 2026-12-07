import type { NextFunction, Request, Response } from 'express';
import jwt from 'jsonwebtoken';

import { env } from '../config/env.js';
import { AppError } from '../utils/errors.js';

export interface AuthPayload {
  sub: string;
  email: string;
}

export interface AuthenticatedRequest extends Request {
  auth?: AuthPayload;
}

export function signAccessToken(payload: AuthPayload): string {
  return jwt.sign(payload, env.JWT_SECRET, {
    expiresIn: env.JWT_EXPIRES_IN as jwt.SignOptions['expiresIn'],
  });
}

export function requireAuth(
  req: AuthenticatedRequest,
  _res: Response,
  next: NextFunction,
): void {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    next(
      new AppError(
        401,
        'Sesi tidak ditemukan. Silakan masuk kembali.',
        'SESSION_EXPIRED',
      ),
    );
    return;
  }

  const token = header.slice('Bearer '.length).trim();
  try {
    const decoded = jwt.verify(token, env.JWT_SECRET) as AuthPayload;
    if (!decoded.sub) {
      throw new Error('Missing subject');
    }
    req.auth = decoded;
    next();
  } catch {
    next(
      new AppError(
        401,
        'Sesi Anda telah berakhir. Silakan masuk ulang.',
        'SESSION_EXPIRED',
      ),
    );
  }
}
