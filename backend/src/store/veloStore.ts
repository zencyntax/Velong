import type {
  ActivitySessionRecord,
  DailyHabitRecord,
  SportType,
  SquadDto,
  UserRecord,
} from '../types/velo.js';

export interface CreateUserInput {
  id?: string;
  name: string;
  email: string;
  passwordHash: string | null;
  googleId?: string | null;
  hydrationGoalMl?: number;
  stepsGoal?: number;
  streakDays?: number;
  coins?: number;
  streakFreezeCount?: number;
  hasCompletedInitialGoals?: boolean;
  squadId?: string | null;
}

export interface UpsertActivityInput {
  id: string;
  userId: string;
  sportType: SportType;
  title: string;
  notes: string;
  startedAt: string;
  durationSeconds: number;
  distanceKm: number;
  calories: number;
  routePoints: { lat: number; lng: number }[];
}

export interface VeloStore {
  readonly mode: 'postgresql' | 'memory';

  findUserById(id: string): Promise<UserRecord | null>;
  findUserByEmail(email: string): Promise<UserRecord | null>;
  createUser(input: CreateUserInput): Promise<UserRecord>;
  updateUser(
    id: string,
    patch: Partial<Omit<UserRecord, 'id' | 'email'>>,
  ): Promise<UserRecord>;
  createPasswordResetToken(
    userId: string,
    tokenHash: string,
    expiresAt: Date,
  ): Promise<void>;

  getOrCreateHabit(userId: string, dateKey: string): Promise<DailyHabitRecord>;
  saveHabit(habit: DailyHabitRecord): Promise<DailyHabitRecord>;

  listActivities(
    userId: string,
    sportType?: SportType,
  ): Promise<ActivitySessionRecord[]>;
  getActivityById(
    id: string,
    userId: string,
  ): Promise<ActivitySessionRecord | null>;
  upsertActivity(input: UpsertActivityInput): Promise<{
    activity: ActivitySessionRecord;
    created: boolean;
  }>;

  getSquadForUser(userId: string): Promise<SquadDto | null>;
  createSquad(name: string, userId: string): Promise<SquadDto>;
  joinSquadByCode(inviteCode: string, userId: string): Promise<SquadDto>;
  leaveSquad(userId: string): Promise<void>;
}
