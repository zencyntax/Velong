export type SportType = 'run' | 'bike' | 'walk';

export interface RoutePoint {
  lat: number;
  lng: number;
}

export interface UserRecord {
  id: string;
  name: string;
  email: string;
  passwordHash: string | null;
  googleId: string | null;
  hydrationGoalMl: number;
  stepsGoal: number;
  streakDays: number;
  coins: number;
  streakFreezeCount: number;
  hasCompletedInitialGoals: boolean;
  squadId: string | null;
}

export type PublicUser = Omit<UserRecord, 'passwordHash' | 'googleId'>;

export interface DailyHabitRecord {
  userId: string;
  dateKey: string;
  hydrationMl: number;
  stepsCount: number;
  workoutsCompleted: number;
  claimedMissionIds: string[];
}

export interface DailyMissionDto {
  id: string;
  title: string;
  subtitle: string;
  type: 'hydration' | 'steps' | 'workout';
  targetValue: number;
  currentValue: number;
  unitLabel: string;
  coinReward: number;
  isClaimed: boolean;
}

export interface ActivitySessionRecord {
  id: string;
  userId: string;
  userName: string;
  sportType: SportType;
  title: string;
  notes: string;
  startedAt: string;
  durationSeconds: number;
  distanceKm: number;
  calories: number;
  routePoints: RoutePoint[];
}

export interface SquadMemberDto {
  id: string;
  name: string;
  initials: string;
  weeklyDistanceKm: number;
  weeklyPoints: number;
  isCurrentUser: boolean;
}

export interface SquadFeedItemDto {
  id: string;
  activityId: string;
  memberName: string;
  memberInitials: string;
  sportType: SportType;
  title: string;
  distanceKm: number;
  durationSeconds: number;
  createdAt: string;
}

export interface SquadDto {
  id: string;
  name: string;
  inviteCode: string;
  weeklyGoalPoints: number;
  members: SquadMemberDto[];
  feed: SquadFeedItemDto[];
}

export function toPublicUser(user: UserRecord): PublicUser {
  const { passwordHash: _pw, googleId: _gid, ...rest } = user;
  return rest;
}

export function computeInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return 'V';
  if (parts.length === 1) return parts[0][0].toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}
