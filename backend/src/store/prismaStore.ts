import { randomUUID } from 'node:crypto';
import { Prisma, PrismaClient, SportType as PrismaSportType } from '@prisma/client';

import { startOfIsoWeek } from '../services/habitLogic.js';
import {
  computeInitials,
  type ActivitySessionRecord,
  type DailyHabitRecord,
  type RoutePoint,
  type SportType,
  type SquadDto,
  type SquadFeedItemDto,
  type SquadMemberDto,
  type UserRecord,
} from '../types/velo.js';
import { AppError } from '../utils/errors.js';
import type {
  CreateUserInput,
  UpsertActivityInput,
  VeloStore,
} from './veloStore.js';

export class PrismaStore implements VeloStore {
  readonly mode = 'postgresql' as const;

  constructor(private readonly prisma: PrismaClient) {}

  async findUserById(id: string): Promise<UserRecord | null> {
    return this.prisma.user.findUnique({ where: { id } });
  }

  async findUserByEmail(email: string): Promise<UserRecord | null> {
    return this.prisma.user.findUnique({
      where: { email: email.trim().toLowerCase() },
    });
  }

  async createUser(input: CreateUserInput): Promise<UserRecord> {
    try {
      return await this.prisma.user.create({
        data: {
          id: input.id,
          name: input.name.trim(),
          email: input.email.trim().toLowerCase(),
          passwordHash: input.passwordHash,
          googleId: input.googleId ?? null,
          hydrationGoalMl: input.hydrationGoalMl ?? 2000,
          stepsGoal: input.stepsGoal ?? 8000,
          streakDays: input.streakDays ?? 0,
          coins: input.coins ?? 50,
          streakFreezeCount: input.streakFreezeCount ?? 1,
          hasCompletedInitialGoals: input.hasCompletedInitialGoals ?? false,
          squadId: input.squadId ?? null,
        },
      });
    } catch (err) {
      if (
        err instanceof Prisma.PrismaClientKnownRequestError &&
        err.code === 'P2002'
      ) {
        throw new AppError(409, 'Email sudah terdaftar. Silakan masuk.', 'EMAIL_EXISTS');
      }
      throw err;
    }
  }

  async updateUser(
    id: string,
    patch: Partial<Omit<UserRecord, 'id' | 'email'>>,
  ): Promise<UserRecord> {
    return this.prisma.user.update({
      where: { id },
      data: patch,
    });
  }

  async createPasswordResetToken(
    userId: string,
    tokenHash: string,
    expiresAt: Date,
  ): Promise<void> {
    await this.prisma.passwordResetToken.create({
      data: { userId, tokenHash, expiresAt },
    });
  }

  async getOrCreateHabit(
    userId: string,
    dateKey: string,
  ): Promise<DailyHabitRecord> {
    const habit = await this.prisma.dailyHabit.upsert({
      where: { userId_dateKey: { userId, dateKey } },
      update: {},
      create: { userId, dateKey },
    });
    return {
      userId: habit.userId,
      dateKey: habit.dateKey,
      hydrationMl: habit.hydrationMl,
      stepsCount: habit.stepsCount,
      workoutsCompleted: habit.workoutsCompleted,
      claimedMissionIds: habit.claimedMissionIds,
    };
  }

  async saveHabit(habit: DailyHabitRecord): Promise<DailyHabitRecord> {
    const saved = await this.prisma.dailyHabit.upsert({
      where: {
        userId_dateKey: { userId: habit.userId, dateKey: habit.dateKey },
      },
      update: {
        hydrationMl: habit.hydrationMl,
        stepsCount: habit.stepsCount,
        workoutsCompleted: habit.workoutsCompleted,
        claimedMissionIds: habit.claimedMissionIds,
      },
      create: {
        userId: habit.userId,
        dateKey: habit.dateKey,
        hydrationMl: habit.hydrationMl,
        stepsCount: habit.stepsCount,
        workoutsCompleted: habit.workoutsCompleted,
        claimedMissionIds: habit.claimedMissionIds,
      },
    });
    return {
      userId: saved.userId,
      dateKey: saved.dateKey,
      hydrationMl: saved.hydrationMl,
      stepsCount: saved.stepsCount,
      workoutsCompleted: saved.workoutsCompleted,
      claimedMissionIds: saved.claimedMissionIds,
    };
  }

  async listActivities(
    userId: string,
    sportType?: SportType,
  ): Promise<ActivitySessionRecord[]> {
    const rows = await this.prisma.activitySession.findMany({
      where: {
        userId,
        ...(sportType ? { sportType: sportType as PrismaSportType } : {}),
      },
      include: { user: { select: { name: true } } },
      orderBy: { startedAt: 'desc' },
    });

    return rows.map((r) => ({
      id: r.id,
      userId: r.userId,
      userName: r.user.name,
      sportType: r.sportType as SportType,
      title: r.title,
      notes: r.notes,
      startedAt: r.startedAt.toISOString(),
      durationSeconds: r.durationSeconds,
      distanceKm: r.distanceKm,
      calories: r.calories,
      routePoints: (r.routePointsJson as unknown as RoutePoint[]) ?? [],
    }));
  }

  async getActivityById(
    id: string,
    userId: string,
  ): Promise<ActivitySessionRecord | null> {
    const r = await this.prisma.activitySession.findFirst({
      where: { id, userId },
      include: { user: { select: { name: true } } },
    });
    if (!r) return null;
    return {
      id: r.id,
      userId: r.userId,
      userName: r.user.name,
      sportType: r.sportType as SportType,
      title: r.title,
      notes: r.notes,
      startedAt: r.startedAt.toISOString(),
      durationSeconds: r.durationSeconds,
      distanceKm: r.distanceKm,
      calories: r.calories,
      routePoints: (r.routePointsJson as unknown as RoutePoint[]) ?? [],
    };
  }

  async upsertActivity(input: UpsertActivityInput): Promise<{
    activity: ActivitySessionRecord;
    created: boolean;
  }> {
    const existing = await this.prisma.activitySession.findUnique({
      where: { id: input.id },
      select: { id: true },
    });

    const saved = await this.prisma.activitySession.upsert({
      where: { id: input.id },
      update: {
        sportType: input.sportType as PrismaSportType,
        title: input.title,
        notes: input.notes,
        startedAt: new Date(input.startedAt),
        durationSeconds: input.durationSeconds,
        distanceKm: input.distanceKm,
        calories: input.calories,
        routePointsJson: input.routePoints as unknown as Prisma.InputJsonValue,
      },
      create: {
        id: input.id,
        userId: input.userId,
        sportType: input.sportType as PrismaSportType,
        title: input.title,
        notes: input.notes,
        startedAt: new Date(input.startedAt),
        durationSeconds: input.durationSeconds,
        distanceKm: input.distanceKm,
        calories: input.calories,
        routePointsJson: input.routePoints as unknown as Prisma.InputJsonValue,
      },
      include: { user: { select: { name: true } } },
    });

    return {
      created: !existing,
      activity: {
        id: saved.id,
        userId: saved.userId,
        userName: saved.user.name,
        sportType: saved.sportType as SportType,
        title: saved.title,
        notes: saved.notes,
        startedAt: saved.startedAt.toISOString(),
        durationSeconds: saved.durationSeconds,
        distanceKm: saved.distanceKm,
        calories: saved.calories,
        routePoints: (saved.routePointsJson as unknown as RoutePoint[]) ?? [],
      },
    };
  }

  async getSquadForUser(userId: string): Promise<SquadDto | null> {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { squadId: true },
    });
    if (!user?.squadId) return null;
    return this.loadSquadDto(user.squadId, userId);
  }

  async createSquad(name: string, userId: string): Promise<SquadDto> {
    const trimmed = name.trim();
    if (trimmed.length < 3) {
      throw new AppError(400, 'Nama squad minimal 3 karakter.', 'INVALID_SQUAD_NAME');
    }
    const inviteCode = `VELO-${Math.floor(1000 + Math.random() * 9000)}`;
    const squad = await this.prisma.squad.create({
      data: {
        id: `squad-${randomUUID()}`,
        name: trimmed,
        inviteCode,
        weeklyGoalPoints: 1500,
      },
    });
    await this.prisma.user.update({
      where: { id: userId },
      data: { squadId: squad.id },
    });
    return this.loadSquadDto(squad.id, userId);
  }

  async joinSquadByCode(inviteCode: string, userId: string): Promise<SquadDto> {
    const normalized = inviteCode.trim().toUpperCase();
    const squad = await this.prisma.squad.findUnique({
      where: { inviteCode: normalized },
    });
    if (!squad) {
      throw new AppError(
        404,
        'Kode undangan tidak ditemukan. Periksa kembali kode squad.',
        'SQUAD_NOT_FOUND',
      );
    }
    await this.prisma.user.update({
      where: { id: userId },
      data: { squadId: squad.id },
    });
    return this.loadSquadDto(squad.id, userId);
  }

  async leaveSquad(userId: string): Promise<void> {
    await this.prisma.user.update({
      where: { id: userId },
      data: { squadId: null },
    });
  }

  private async loadSquadDto(
    squadId: string,
    currentUserId: string,
  ): Promise<SquadDto> {
    const squad = await this.prisma.squad.findUniqueOrThrow({
      where: { id: squadId },
      include: {
        members: {
          select: { id: true, name: true },
        },
      },
    });

    const memberIds = squad.members.map((m) => m.id);
    const weekStart = startOfIsoWeek();

    const weeklyActs = await this.prisma.activitySession.findMany({
      where: {
        userId: { in: memberIds },
        startedAt: { gte: weekStart },
      },
      select: {
        userId: true,
        distanceKm: true,
      },
    });

    const members: SquadMemberDto[] = squad.members.map((m) => {
      const userActs = weeklyActs.filter((a) => a.userId === m.id);
      const dist = userActs.reduce((sum, a) => sum + a.distanceKm, 0);
      const pts = userActs.reduce(
        (sum, a) => sum + Math.max(20, Math.round(a.distanceKm * 25)),
        0,
      );
      return {
        id: m.id,
        name: m.name,
        initials: computeInitials(m.name),
        weeklyDistanceKm: Number(dist.toFixed(2)),
        weeklyPoints: pts,
        isCurrentUser: m.id === currentUserId,
      };
    });

    const recentActs = await this.prisma.activitySession.findMany({
      where: { userId: { in: memberIds } },
      include: { user: { select: { name: true } } },
      orderBy: { startedAt: 'desc' },
      take: 20,
    });

    const feed: SquadFeedItemDto[] = recentActs.map((a) => ({
      id: `feed-${a.id}`,
      activityId: a.id,
      memberName: a.user.name,
      memberInitials: computeInitials(a.user.name),
      sportType: a.sportType as SportType,
      title: a.title,
      distanceKm: a.distanceKm,
      durationSeconds: a.durationSeconds,
      createdAt: a.startedAt.toISOString(),
    }));

    return {
      id: squad.id,
      name: squad.name,
      inviteCode: squad.inviteCode,
      weeklyGoalPoints: squad.weeklyGoalPoints,
      members,
      feed,
    };
  }
}
