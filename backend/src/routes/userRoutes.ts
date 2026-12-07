import { Router } from 'express';
import { z } from 'zod';

import {
  requireAuth,
  type AuthenticatedRequest,
} from '../middleware/auth.js';
import type { VeloStore } from '../store/veloStore.js';
import { toPublicUser } from '../types/velo.js';
import { AppError } from '../utils/errors.js';

const updateGoalsSchema = z.object({
  hydrationGoalMl: z.number().int().min(500).max(6000),
  stepsGoal: z.number().int().min(1000).max(50000),
  hasCompletedInitialGoals: z.boolean().optional(),
});

export function createUserRouter(store: VeloStore): Router {
  const router = Router();

  router.get('/me', requireAuth, async (req: AuthenticatedRequest, res, next) => {
    try {
      const user = await store.findUserById(req.auth!.sub);
      if (!user) {
        throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
      }
      res.json({ user: toPublicUser(user) });
    } catch (err) {
      next(err);
    }
  });

  router.patch(
    '/me/goals',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = updateGoalsSchema.parse(req.body);
        const updated = await store.updateUser(req.auth!.sub, {
          hydrationGoalMl: body.hydrationGoalMl,
          stepsGoal: body.stepsGoal,
          hasCompletedInitialGoals: body.hasCompletedInitialGoals ?? true,
        });
        res.json({ user: toPublicUser(updated) });
      } catch (err) {
        next(err);
      }
    },
  );

  return router;
}
