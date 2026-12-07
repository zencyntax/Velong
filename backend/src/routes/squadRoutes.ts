import { Router } from 'express';
import { z } from 'zod';

import {
  requireAuth,
  type AuthenticatedRequest,
} from '../middleware/auth.js';
import type { VeloStore } from '../store/veloStore.js';

const createSquadSchema = z.object({
  name: z.string().trim().min(3, 'Nama squad minimal 3 karakter.').max(60),
});

const joinSquadSchema = z.object({
  inviteCode: z.string().trim().min(3, 'Kode undangan wajib diisi.'),
});

export function createSquadRouter(store: VeloStore): Router {
  const router = Router();

  router.get(
    '/me',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const squad = await store.getSquadForUser(req.auth!.sub);
        res.json({ squad });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = createSquadSchema.parse(req.body);
        const squad = await store.createSquad(body.name, req.auth!.sub);
        res.status(201).json({ squad });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/join',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = joinSquadSchema.parse(req.body);
        const squad = await store.joinSquadByCode(
          body.inviteCode,
          req.auth!.sub,
        );
        res.json({ squad });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/leave',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        await store.leaveSquad(req.auth!.sub);
        res.json({ ok: true });
      } catch (err) {
        next(err);
      }
    },
  );

  return router;
}
