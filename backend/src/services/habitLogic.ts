import type {
  DailyHabitRecord,
  DailyMissionDto,
  PublicUser,
} from '../types/velo.js';

export function todayDateKey(date = new Date()): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function buildDailyMissions(
  user: PublicUser,
  habit: DailyHabitRecord,
): DailyMissionDto[] {
  const stepTarget = Math.min(5000, user.stepsGoal);
  return [
    {
      id: 'mission_hydration',
      title: 'Hidrasi Penuh',
      subtitle: `Capai target minum ${user.hydrationGoalMl} ml hari ini`,
      type: 'hydration',
      targetValue: user.hydrationGoalMl,
      currentValue: habit.hydrationMl,
      unitLabel: 'ml',
      coinReward: 40,
      isClaimed: habit.claimedMissionIds.includes('mission_hydration'),
    },
    {
      id: 'mission_steps',
      title: 'Langkah Aktif',
      subtitle: `Capai ${stepTarget} langkah harian`,
      type: 'steps',
      targetValue: stepTarget,
      currentValue: habit.stepsCount,
      unitLabel: 'langkah',
      coinReward: 40,
      isClaimed: habit.claimedMissionIds.includes('mission_steps'),
    },
    {
      id: 'mission_workout',
      title: 'Gerak GPS',
      subtitle: 'Selesaikan 1 sesi olahraga (Lari, Sepeda, atau Jalan)',
      type: 'workout',
      targetValue: 1,
      currentValue: habit.workoutsCompleted,
      unitLabel: 'sesi',
      coinReward: 60,
      isClaimed: habit.claimedMissionIds.includes('mission_workout'),
    },
  ];
}

export interface StreakRolloverOutcome {
  nextStreakDays: number;
  nextFreezeCount: number;
  targetMet: boolean;
  usedFreeze: boolean;
  streakReset: boolean;
}

export function evaluateDayRollover(
  user: PublicUser,
  habit: DailyHabitRecord,
): StreakRolloverOutcome {
  const metHydration = habit.hydrationMl >= user.hydrationGoalMl;
  const metSteps = habit.stepsCount >= user.stepsGoal;
  const metWorkout = habit.workoutsCompleted >= 1;
  const targetMet = metHydration || metSteps || metWorkout;

  if (targetMet) {
    return {
      nextStreakDays: user.streakDays + 1,
      nextFreezeCount: user.streakFreezeCount,
      targetMet: true,
      usedFreeze: false,
      streakReset: false,
    };
  }

  if (user.streakDays > 0 && user.streakFreezeCount > 0) {
    return {
      nextStreakDays: user.streakDays,
      nextFreezeCount: user.streakFreezeCount - 1,
      targetMet: false,
      usedFreeze: true,
      streakReset: false,
    };
  }

  return {
    nextStreakDays: 0,
    nextFreezeCount: user.streakFreezeCount,
    targetMet: false,
    usedFreeze: false,
    streakReset: user.streakDays > 0,
  };
}

export function startOfIsoWeek(date = new Date()): Date {
  const copy = new Date(date);
  const day = copy.getDay(); // 0 (Sun) - 6 (Sat)
  const diffToMonday = day === 0 ? -6 : 1 - day;
  copy.setDate(copy.getDate() + diffToMonday);
  copy.setHours(0, 0, 0, 0);
  return copy;
}
