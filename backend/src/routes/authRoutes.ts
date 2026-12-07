import { createHash, randomBytes } from 'node:crypto';
import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { z } from 'zod';

import { signAccessToken } from '../middleware/auth.js';
import type { VeloStore } from '../store/veloStore.js';
import { toPublicUser } from '../types/velo.js';
import { AppError } from '../utils/errors.js';

const registerSchema = z.object({
  name: z.string().trim().min(2, 'Nama lengkap minimal 2 karakter.'),
  email: z.string().trim().email('Format email tidak valid.'),
  password: z.string().min(6, 'Kata sandi minimal 6 karakter.'),
});

const loginSchema = z.object({
  email: z.string().trim().email('Format email tidak valid.'),
  password: z.string().min(1, 'Kata sandi wajib diisi.'),
});

const googleSchema = z.object({
  email: z.string().trim().email().optional(),
  name: z.string().trim().min(2).optional(),
  googleId: z.string().optional(),
  isNewAccountHint: z.boolean().optional(),
});

const forgotSchema = z.object({
  email: z.string().trim().email('Masukkan alamat email yang valid.'),
});

export function createAuthRouter(store: VeloStore): Router {
  const router = Router();

  router.post('/register', async (req, res, next) => {
    try {
      const body = registerSchema.parse(req.body);
      const passwordHash = await bcrypt.hash(body.password, 10);
      const user = await store.createUser({
        name: body.name,
        email: body.email,
        passwordHash,
        hasCompletedInitialGoals: false,
      });

      const token = signAccessToken({ sub: user.id, email: user.email });
      res.status(201).json({ token, user: toPublicUser(user) });
    } catch (err) {
      next(err);
    }
  });

  router.post('/login', async (req, res, next) => {
    try {
      const body = loginSchema.parse(req.body);
      const user = await store.findUserByEmail(body.email);
      if (!user || !user.passwordHash) {
        throw new AppError(
          401,
          'Email tidak ditemukan atau belum memiliki kata sandi.',
          'INVALID_CREDENTIALS',
        );
      }

      const valid = await bcrypt.compare(body.password, user.passwordHash);
      if (!valid) {
        throw new AppError(
          401,
          'Kata sandi salah. Silakan periksa kembali.',
          'INVALID_CREDENTIALS',
        );
      }

      const token = signAccessToken({ sub: user.id, email: user.email });
      res.json({ token, user: toPublicUser(user) });
    } catch (err) {
      next(err);
    }
  });

  router.post('/google', async (req, res, next) => {
    try {
      const body = googleSchema.parse(req.body ?? {});
      const targetEmail =
        body.email?.toLowerCase() ??
        (body.isNewAccountHint
          ? `atlet.${Date.now()}@velo.id`
          : 'raka.pratama@velo.id');

      let user = await store.findUserByEmail(targetEmail);
      if (!user) {
        user = await store.createUser({
          name: body.name ?? 'Atlet Velo',
          email: targetEmail,
          passwordHash: null,
          googleId: body.googleId ?? `google-${Date.now()}`,
          hasCompletedInitialGoals: false,
        });
      }

      const token = signAccessToken({ sub: user.id, email: user.email });
      res.json({ token, user: toPublicUser(user) });
    } catch (err) {
      next(err);
    }
  });

  router.post('/forgot-password', async (req, res, next) => {
    try {
      const body = forgotSchema.parse(req.body);
      const user = await store.findUserByEmail(body.email);
      if (user) {
        const rawToken = randomBytes(24).toString('hex');
        const tokenHash = createHash('sha256').update(rawToken).digest('hex');
        const expiresAt = new Date(Date.now() + 60 * 60 * 1000);
        await store.createPasswordResetToken(user.id, tokenHash, expiresAt);
      }
      res.json({
        message:
          'Jika email terdaftar, tautan pemulihan kata sandi telah dikirim.',
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
