import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { z } from 'zod';

import {
  requireAuth,
  type AuthenticatedRequest,
} from '../middleware/auth.js';
import { todayDateKey } from '../services/habitLogic.js';
import type { VeloStore } from '../store/veloStore.js';
import type { SportType } from '../types/velo.js';
import { AppError } from '../utils/errors.js';

const routePointSchema = z.object({
  lat: z.number(),
  lng: z.number(),
});

const createActivitySchema = z.object({
  id: z.string().min(1).optional(),
  sportType: z.enum(['run', 'bike', 'walk']),
  title: z.string().trim().min(1).max(120),
  notes: z.string().max(500).optional().default(''),
  startedAt: z.string().datetime(),
  durationSeconds: z.number().int().positive(),
  distanceKm: z.number().nonnegative(),
  calories: z.number().int().nonnegative(),
  routePoints: z.array(routePointSchema).default([]),
});

const batchSyncSchema = z.object({
  activities: z.array(createActivitySchema).max(50),
});

export function createActivityRouter(store: VeloStore): Router {
  const router = Router();

  router.get('/', requireAuth, async (req: AuthenticatedRequest, res, next) => {
    try {
      const sportQuery = req.query.sportType;
      let filter: SportType | undefined;
      if (
        sportQuery === 'run' ||
        sportQuery === 'bike' ||
        sportQuery === 'walk'
      ) {
        filter = sportQuery;
      }
      const activities = await store.listActivities(req.auth!.sub, filter);
      res.json({ activities });
    } catch (err) {
      next(err);
    }
  });

  router.get(
    '/:id',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const activity = await store.getActivityById(
          String(req.params.id),
          req.auth!.sub,
        );
        if (!activity) {
          throw new AppError(
            404,
            'Aktivitas tidak ditemukan.',
            'ACTIVITY_NOT_FOUND',
          );
        }
        res.json({ activity });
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
        const body = createActivitySchema.parse(req.body);
        const { activity, created } = await store.upsertActivity({
          id: body.id ?? randomUUID(),
          userId: req.auth!.sub,
          sportType: body.sportType,
          title: body.title,
          notes: body.notes,
          startedAt: body.startedAt,
          durationSeconds: body.durationSeconds,
          distanceKm: body.distanceKm,
          calories: body.calories,
          routePoints: body.routePoints,
        });

        if (created) {
          const habit = await store.getOrCreateHabit(
            req.auth!.sub,
            todayDateKey(),
          );
          await store.saveHabit({
            ...habit,
            workoutsCompleted: habit.workoutsCompleted + 1,
          });
        }

        res.status(created ? 201 : 200).json({ activity });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/sync',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = batchSyncSchema.parse(req.body);
        const synced = [];
        let newlyCreatedCount = 0;

        for (const item of body.activities) {
          const { activity, created } = await store.upsertActivity({
            id: item.id ?? randomUUID(),
            userId: req.auth!.sub,
            sportType: item.sportType,
            title: item.title,
            notes: item.notes,
            startedAt: item.startedAt,
            durationSeconds: item.durationSeconds,
            distanceKm: item.distanceKm,
            calories: item.calories,
            routePoints: item.routePoints,
          });
          synced.push(activity);
          if (created) newlyCreatedCount++;
        }

        if (newlyCreatedCount > 0) {
          const habit = await store.getOrCreateHabit(
            req.auth!.sub,
            todayDateKey(),
          );
          await store.saveHabit({
            ...habit,
            workoutsCompleted: habit.workoutsCompleted + newlyCreatedCount,
          });
        }

        res.json({
          syncedCount: synced.length,
          activities: synced,
        });
      } catch (err) {
        next(err);
      }
    },
  );

  return router;
}
