import { Router } from 'express';
import { z } from 'zod';

import {
  requireAuth,
  type AuthenticatedRequest,
} from '../middleware/auth.js';
import {
  buildDailyMissions,
  evaluateDayRollover,
  todayDateKey,
} from '../services/habitLogic.js';
import type { VeloStore } from '../store/veloStore.js';
import { toPublicUser } from '../types/velo.js';
import { AppError } from '../utils/errors.js';

const hydrationDeltaSchema = z.object({
  deltaMl: z.number().int().min(-2000).max(2000),
  dateKey: z.string().optional(),
});

const stepsDeltaSchema = z.object({
  deltaSteps: z.number().int().min(-20000).max(50000),
  dateKey: z.string().optional(),
});

export function createHabitRouter(store: VeloStore): Router {
  const router = Router();

  router.get(
    '/today',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const user = await store.findUserById(req.auth!.sub);
        if (!user) {
          throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
        }
        const dateKey =
          typeof req.query.dateKey === 'string' && req.query.dateKey
            ? req.query.dateKey
            : todayDateKey();
        const habit = await store.getOrCreateHabit(user.id, dateKey);
        const publicUser = toPublicUser(user);
        res.json({
          habit,
          missions: buildDailyMissions(publicUser, habit),
        });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/today/hydration',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = hydrationDeltaSchema.parse(req.body);
        const user = await store.findUserById(req.auth!.sub);
        if (!user) {
          throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
        }
        const dateKey = body.dateKey ?? todayDateKey();
        const habit = await store.getOrCreateHabit(user.id, dateKey);
        const saved = await store.saveHabit({
          ...habit,
          hydrationMl: Math.max(0, habit.hydrationMl + body.deltaMl),
        });
        const publicUser = toPublicUser(user);
        res.json({
          habit: saved,
          missions: buildDailyMissions(publicUser, saved),
        });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/today/steps',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const body = stepsDeltaSchema.parse(req.body);
        const user = await store.findUserById(req.auth!.sub);
        if (!user) {
          throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
        }
        const dateKey = body.dateKey ?? todayDateKey();
        const habit = await store.getOrCreateHabit(user.id, dateKey);
        const saved = await store.saveHabit({
          ...habit,
          stepsCount: Math.max(0, habit.stepsCount + body.deltaSteps),
        });
        const publicUser = toPublicUser(user);
        res.json({
          habit: saved,
          missions: buildDailyMissions(publicUser, saved),
        });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/today/missions/:missionId/claim',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const missionId = String(req.params.missionId);
        const user = await store.findUserById(req.auth!.sub);
        if (!user) {
          throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
        }
        const dateKey =
          typeof req.body?.dateKey === 'string'
            ? req.body.dateKey
            : todayDateKey();
        const habit = await store.getOrCreateHabit(user.id, dateKey);
        const publicUser = toPublicUser(user);
        const missions = buildDailyMissions(publicUser, habit);
        const mission = missions.find((m) => m.id === missionId);

        if (!mission) {
          throw new AppError(404, 'Misi tidak ditemukan.', 'MISSION_NOT_FOUND');
        }
        if (mission.currentValue < mission.targetValue) {
          throw new AppError(
            400,
            'Target misi belum tercapai.',
            'MISSION_INCOMPLETE',
          );
        }
        if (mission.isClaimed) {
          throw new AppError(
            409,
            'Hadiah misi sudah diklaim hari ini.',
            'MISSION_ALREADY_CLAIMED',
          );
        }

        const nextHabit = await store.saveHabit({
          ...habit,
          claimedMissionIds: [...habit.claimedMissionIds, missionId],
        });
        const updatedUser = await store.updateUser(user.id, {
          coins: user.coins + mission.coinReward,
        });
        const nextPublic = toPublicUser(updatedUser);

        res.json({
          missionId,
          coinReward: mission.coinReward,
          user: nextPublic,
          habit: nextHabit,
          missions: buildDailyMissions(nextPublic, nextHabit),
        });
      } catch (err) {
        next(err);
      }
    },
  );

  router.post(
    '/rollover',
    requireAuth,
    async (req: AuthenticatedRequest, res, next) => {
      try {
        const user = await store.findUserById(req.auth!.sub);
        if (!user) {
          throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
        }
        const dateKey =
          typeof req.body?.dateKey === 'string'
            ? req.body.dateKey
            : todayDateKey();
        const currentHabit = await store.getOrCreateHabit(user.id, dateKey);
        const publicUser = toPublicUser(user);
        const outcome = evaluateDayRollover(publicUser, currentHabit);

        const updatedUser = await store.updateUser(user.id, {
          streakDays: outcome.nextStreakDays,
          streakFreezeCount: outcome.nextFreezeCount,
        });

        const resetHabit = await store.saveHabit({
          userId: user.id,
          dateKey,
          hydrationMl: 0,
          stepsCount: 0,
          workoutsCompleted: 0,
          claimedMissionIds: [],
        });

        const nextPublic = toPublicUser(updatedUser);
        res.json({
          ...outcome,
          user: nextPublic,
          habit: resetHabit,
          missions: buildDailyMissions(nextPublic, resetHabit),
        });
      } catch (err) {
        next(err);
      }
    },
  );

  return router;
}
