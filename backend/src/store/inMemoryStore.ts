import { randomUUID } from 'node:crypto';
import bcrypt from 'bcryptjs';

import { startOfIsoWeek } from '../services/habitLogic.js';
import {
  computeInitials,
  type ActivitySessionRecord,
  type DailyHabitRecord,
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

interface SquadInternal {
  id: string;
  name: string;
  inviteCode: string;
  weeklyGoalPoints: number;
}

export class InMemoryStore implements VeloStore {
  readonly mode = 'memory' as const;

  private readonly users = new Map<string, UserRecord>();
  private readonly habits = new Map<string, DailyHabitRecord>();
  private readonly activities = new Map<string, ActivitySessionRecord>();
  private readonly squads = new Map<string, SquadInternal>();
  private readonly resetTokens: Array<{
    userId: string;
    tokenHash: string;
    expiresAt: Date;
  }> = [];

  constructor(seedDemo = true) {
    if (seedDemo) {
      this.seed();
    }
  }

  private seed(): void {
    const passwordHash = bcrypt.hashSync('password123', 8);

    this.squads.set('squad-jkt', {
      id: 'squad-jkt',
      name: 'Velo Runners JKT',
      inviteCode: 'VELO-2026',
      weeklyGoalPoints: 2500,
    });
    this.squads.set('squad-pagi', {
      id: 'squad-pagi',
      name: 'Tim Pagi Sehat',
      inviteCode: 'PAGI-901',
      weeklyGoalPoints: 1800,
    });

    const raka: UserRecord = {
      id: 'user-raka',
      name: 'Raka Pratama',
      email: 'raka.pratama@velo.id',
      passwordHash,
      googleId: null,
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 7,
      coins: 340,
      streakFreezeCount: 2,
      hasCompletedInitialGoals: true,
      squadId: 'squad-jkt',
    };
    const nadia: UserRecord = {
      id: 'm-nadia',
      name: 'Nadia Kusuma',
      email: 'nadia@velo.id',
      passwordHash,
      googleId: null,
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 9,
      coins: 410,
      streakFreezeCount: 1,
      hasCompletedInitialGoals: true,
      squadId: 'squad-jkt',
    };
    const bagas: UserRecord = {
      id: 'm-bagas',
      name: 'Bagas Mahendra',
      email: 'bagas@velo.id',
      passwordHash,
      googleId: null,
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 4,
      coins: 190,
      streakFreezeCount: 1,
      hasCompletedInitialGoals: true,
      squadId: 'squad-pagi',
    };

    this.users.set(raka.id, raka);
    this.users.set(nadia.id, nadia);
    this.users.set(bagas.id, bagas);

    const now = Date.now();
    const seedActs: ActivitySessionRecord[] = [
      {
        id: 'act-1',
        userId: raka.id,
        userName: raka.name,
        sportType: 'run',
        title: 'Lari Pagi GBK',
        notes: 'Pace stabil, cuaca cerah.',
        startedAt: new Date(now - 3 * 3600 * 1000).toISOString(),
        durationSeconds: 1840,
        distanceKm: 5.24,
        calories: 368,
        routePoints: [
          { lat: -6.2146, lng: 106.8205 },
          { lat: -6.2122, lng: 106.8213 },
          { lat: -6.2098, lng: 106.8221 },
          { lat: -6.2082, lng: 106.824 },
        ],
      },
      {
        id: 'act-nadia-1',
        userId: nadia.id,
        userName: nadia.name,
        sportType: 'run',
        title: 'Interval 6K Kemang',
        notes: 'Sprint 400m x 6.',
        startedAt: new Date(now - 2 * 3600 * 1000).toISOString(),
        durationSeconds: 1980,
        distanceKm: 6.1,
        calories: 420,
        routePoints: [
          { lat: -6.261, lng: 106.814 },
          { lat: -6.259, lng: 106.817 },
        ],
      },
      {
        id: 'act-bagas-1',
        userId: bagas.id,
        userName: bagas.name,
        sportType: 'walk',
        title: 'Jalan Cepat Pagi',
        notes: '',
        startedAt: new Date(now - 4 * 3600 * 1000).toISOString(),
        durationSeconds: 3100,
        distanceKm: 5.0,
        calories: 230,
        routePoints: [
          { lat: -6.205, lng: 106.827 },
          { lat: -6.203, lng: 106.829 },
        ],
      },
    ];

    for (const act of seedActs) {
      this.activities.set(act.id, act);
    }
  }

  async findUserById(id: string): Promise<UserRecord | null> {
    const user = this.users.get(id);
    return user ? { ...user } : null;
  }

  async findUserByEmail(email: string): Promise<UserRecord | null> {
    const normalized = email.trim().toLowerCase();
    for (const user of this.users.values()) {
      if (user.email.toLowerCase() === normalized) {
        return { ...user };
      }
    }
    return null;
  }

  async createUser(input: CreateUserInput): Promise<UserRecord> {
    const existing = await this.findUserByEmail(input.email);
    if (existing) {
      throw new AppError(409, 'Email sudah terdaftar. Silakan masuk.', 'EMAIL_EXISTS');
    }
    const user: UserRecord = {
      id: input.id ?? randomUUID(),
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
    };
    this.users.set(user.id, user);
    return { ...user };
  }

  async updateUser(
    id: string,
    patch: Partial<Omit<UserRecord, 'id' | 'email'>>,
  ): Promise<UserRecord> {
    const current = this.users.get(id);
    if (!current) {
      throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
    }
    const updated: UserRecord = { ...current, ...patch };
    this.users.set(id, updated);
    return { ...updated };
  }

  async createPasswordResetToken(
    userId: string,
    tokenHash: string,
    expiresAt: Date,
  ): Promise<void> {
    this.resetTokens.push({ userId, tokenHash, expiresAt });
  }

  async getOrCreateHabit(
    userId: string,
    dateKey: string,
  ): Promise<DailyHabitRecord> {
    const key = `${userId}::${dateKey}`;
    const existing = this.habits.get(key);
    if (existing) {
      return { ...existing, claimedMissionIds: [...existing.claimedMissionIds] };
    }
    const created: DailyHabitRecord = {
      userId,
      dateKey,
      hydrationMl: 0,
      stepsCount: 0,
      workoutsCompleted: 0,
      claimedMissionIds: [],
    };
    this.habits.set(key, created);
    return { ...created, claimedMissionIds: [] };
  }

  async saveHabit(habit: DailyHabitRecord): Promise<DailyHabitRecord> {
    const key = `${habit.userId}::${habit.dateKey}`;
    const saved: DailyHabitRecord = {
      ...habit,
      claimedMissionIds: [...habit.claimedMissionIds],
    };
    this.habits.set(key, saved);
    return { ...saved, claimedMissionIds: [...saved.claimedMissionIds] };
  }

  async listActivities(
    userId: string,
    sportType?: SportType,
  ): Promise<ActivitySessionRecord[]> {
    const items = Array.from(this.activities.values()).filter(
      (a) => a.userId === userId && (!sportType || a.sportType === sportType),
    );
    items.sort(
      (a, b) =>
        new Date(b.startedAt).getTime() - new Date(a.startedAt).getTime(),
    );
    return items.map((a) => ({ ...a, routePoints: [...a.routePoints] }));
  }

  async getActivityById(
    id: string,
    userId: string,
  ): Promise<ActivitySessionRecord | null> {
    const item = this.activities.get(id);
    if (!item || item.userId !== userId) return null;
    return { ...item, routePoints: [...item.routePoints] };
  }

  async upsertActivity(input: UpsertActivityInput): Promise<{
    activity: ActivitySessionRecord;
    created: boolean;
  }> {
    const user = this.users.get(input.userId);
    if (!user) {
      throw new AppError(404, 'Pengguna tidak ditemukan.', 'USER_NOT_FOUND');
    }
    const existing = this.activities.get(input.id);
    const record: ActivitySessionRecord = {
      id: input.id,
      userId: input.userId,
      userName: user.name,
      sportType: input.sportType,
      title: input.title,
      notes: input.notes,
      startedAt: input.startedAt,
      durationSeconds: input.durationSeconds,
      distanceKm: input.distanceKm,
      calories: input.calories,
      routePoints: [...input.routePoints],
    };
    this.activities.set(record.id, record);
    return { activity: { ...record }, created: !existing };
  }

  async getSquadForUser(userId: string): Promise<SquadDto | null> {
    const user = this.users.get(userId);
    if (!user || !user.squadId) return null;
    const squad = this.squads.get(user.squadId);
    if (!squad) return null;
    return this.buildSquadDto(squad, userId);
  }

  async createSquad(name: string, userId: string): Promise<SquadDto> {
    const trimmed = name.trim();
    if (trimmed.length < 3) {
      throw new AppError(400, 'Nama squad minimal 3 karakter.', 'INVALID_SQUAD_NAME');
    }
    const id = `squad-${randomUUID()}`;
    const code = `VELO-${Math.floor(1000 + Math.random() * 9000)}`;
    const squad: SquadInternal = {
      id,
      name: trimmed,
      inviteCode: code,
      weeklyGoalPoints: 1500,
    };
    this.squads.set(id, squad);
    await this.updateUser(userId, { squadId: id });
    return this.buildSquadDto(squad, userId);
  }

  async joinSquadByCode(inviteCode: string, userId: string): Promise<SquadDto> {
    const normalized = inviteCode.trim().toUpperCase();
    let target: SquadInternal | null = null;
    for (const s of this.squads.values()) {
      if (s.inviteCode.toUpperCase() === normalized) {
        target = s;
        break;
      }
    }
    if (!target) {
      throw new AppError(
        404,
        'Kode undangan tidak ditemukan. Periksa kembali kode squad.',
        'SQUAD_NOT_FOUND',
      );
    }
    await this.updateUser(userId, { squadId: target.id });
    return this.buildSquadDto(target, userId);
  }

  async leaveSquad(userId: string): Promise<void> {
    await this.updateUser(userId, { squadId: null });
  }

  private buildSquadDto(squad: SquadInternal, currentUserId: string): SquadDto {
    const weekStartMs = startOfIsoWeek().getTime();
    const squadUsers = Array.from(this.users.values()).filter(
      (u) => u.squadId === squad.id,
    );
    const memberIds = new Set(squadUsers.map((u) => u.id));

    const weeklyActs = Array.from(this.activities.values()).filter(
      (a) =>
        memberIds.has(a.userId) &&
        new Date(a.startedAt).getTime() >= weekStartMs,
    );

    const members: SquadMemberDto[] = squadUsers.map((u) => {
      const userActs = weeklyActs.filter((a) => a.userId === u.id);
      const dist = userActs.reduce((sum, a) => sum + a.distanceKm, 0);
      const pts = userActs.reduce(
        (sum, a) => sum + Math.max(20, Math.round(a.distanceKm * 25)),
        0,
      );
      return {
        id: u.id,
        name: u.name,
        initials: computeInitials(u.name),
        weeklyDistanceKm: Number(dist.toFixed(2)),
        weeklyPoints: pts,
        isCurrentUser: u.id === currentUserId,
      };
    });

    const feedActs = Array.from(this.activities.values())
      .filter((a) => memberIds.has(a.userId))
      .sort(
        (a, b) =>
          new Date(b.startedAt).getTime() - new Date(a.startedAt).getTime(),
      )
      .slice(0, 20);

    const feed: SquadFeedItemDto[] = feedActs.map((a) => ({
      id: `feed-${a.id}`,
      activityId: a.id,
      memberName: a.userName,
      memberInitials: computeInitials(a.userName),
      sportType: a.sportType,
      title: a.title,
      distanceKm: a.distanceKm,
      durationSeconds: a.durationSeconds,
      createdAt: a.startedAt,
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
