import 'dart:math' as math;

import '../../core/network/api_client.dart';
import '../../core/storage/local_prefs.dart';
import '../models/daily_habit_model.dart';
import '../models/mission_model.dart';
import '../models/user_model.dart';

class StreakEvaluationResult {
  const StreakEvaluationResult({
    required this.updatedUser,
    required this.targetMet,
    required this.usedFreeze,
    required this.streakReset,
  });

  final UserProfile updatedUser;
  final bool targetMet;
  final bool usedFreeze;
  final bool streakReset;
}

class HabitRepository {
  HabitRepository(this._prefs, [this._api]);

  final LocalPrefs _prefs;
  final ApiClient? _api;

  String todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  DailyHabitState loadTodayHabit() {
    final key = todayKey();
    return _prefs.getDailyHabit(key) ?? DailyHabitState(dateKey: key);
  }

  Future<DailyHabitState> fetchTodayHabit() async {
    final key = todayKey();
    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.get('/api/habits/today?dateKey=$key');
        final habitJson = res['habit'] as Map<String, dynamic>?;
        if (habitJson != null) {
          final remote = DailyHabitState.fromJson(habitJson);
          await _prefs.saveDailyHabit(remote);
          return remote;
        }
      } on ApiUnreachableException {
        // Fallback to local cache.
      } on ApiException {
        // Fallback to local cache.
      }
    }
    return loadTodayHabit();
  }

  Future<void> saveTodayHabit(DailyHabitState habit) =>
      _prefs.saveDailyHabit(habit);

  Future<DailyHabitState> adjustHydrationRemote(
    DailyHabitState current,
    int deltaMl,
  ) async {
    final nextLocal = current.copyWith(
      hydrationMl: math.max(0, current.hydrationMl + deltaMl),
    );
    await saveTodayHabit(nextLocal);

    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post(
          '/api/habits/today/hydration',
          body: {'deltaMl': deltaMl, 'dateKey': current.dateKey},
        );
        final remote =
            DailyHabitState.fromJson(res['habit'] as Map<String, dynamic>);
        await saveTodayHabit(remote);
        return remote;
      } on ApiUnreachableException {
        // Keep optimistic local update.
      } on ApiException {
        // Keep optimistic local update.
      }
    }
    return nextLocal;
  }

  Future<DailyHabitState> adjustStepsRemote(
    DailyHabitState current,
    int deltaSteps,
  ) async {
    final nextLocal = current.copyWith(
      stepsCount: math.max(0, current.stepsCount + deltaSteps),
    );
    await saveTodayHabit(nextLocal);

    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post(
          '/api/habits/today/steps',
          body: {'deltaSteps': deltaSteps, 'dateKey': current.dateKey},
        );
        final remote =
            DailyHabitState.fromJson(res['habit'] as Map<String, dynamic>);
        await saveTodayHabit(remote);
        return remote;
      } on ApiUnreachableException {
        // Keep optimistic local update.
      } on ApiException {
        // Keep optimistic local update.
      }
    }
    return nextLocal;
  }

  Future<({UserProfile user, DailyHabitState habit, int coinReward})?>
      claimMission({
    required UserProfile user,
    required DailyHabitState habit,
    required DailyMission mission,
  }) async {
    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post(
          '/api/habits/today/missions/${mission.id}/claim',
          body: {'dateKey': habit.dateKey},
        );
        final nextUser =
            UserProfile.fromJson(res['user'] as Map<String, dynamic>);
        final nextHabit =
            DailyHabitState.fromJson(res['habit'] as Map<String, dynamic>);
        await saveTodayHabit(nextHabit);
        await _prefs.saveUserProfile(nextUser);
        return (
          user: nextUser,
          habit: nextHabit,
          coinReward: (res['coinReward'] as num).toInt(),
        );
      } on ApiUnreachableException {
        // Fallback locally.
      }
    }

    final nextHabit = habit.copyWith(
      claimedMissionIds: [...habit.claimedMissionIds, mission.id],
    );
    await saveTodayHabit(nextHabit);
    final nextUser = user.copyWith(coins: user.coins + mission.coinReward);
    await _prefs.saveUserProfile(nextUser);
    return (user: nextUser, habit: nextHabit, coinReward: mission.coinReward);
  }

  Future<StreakEvaluationResult> rolloverDay({
    required UserProfile user,
    required DailyHabitState habit,
  }) async {
    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post(
          '/api/habits/rollover',
          body: {'dateKey': habit.dateKey},
        );
        final nextUser =
            UserProfile.fromJson(res['user'] as Map<String, dynamic>);
        final resetHabit =
            DailyHabitState.fromJson(res['habit'] as Map<String, dynamic>);
        await saveTodayHabit(resetHabit);
        await _prefs.saveUserProfile(nextUser);
        return StreakEvaluationResult(
          updatedUser: nextUser,
          targetMet: res['targetMet'] as bool? ?? false,
          usedFreeze: res['usedFreeze'] as bool? ?? false,
          streakReset: res['streakReset'] as bool? ?? false,
        );
      } on ApiUnreachableException {
        // Fallback locally.
      }
    }

    final eval = evaluateDayRollover(user: user, habit: habit);
    await saveTodayHabit(DailyHabitState(dateKey: todayKey()));
    await _prefs.saveUserProfile(eval.updatedUser);
    return eval;
  }

  List<DailyMission> buildMissions({
    required UserProfile user,
    required DailyHabitState habit,
  }) {
    final stepMissionTarget = math.min(5000, user.stepsGoal);
    return [
      DailyMission(
        id: 'mission_hydration',
        title: 'Hidrasi Penuh',
        subtitle: 'Capai target minum ${user.hydrationGoalMl} ml hari ini',
        type: MissionType.hydration,
        targetValue: user.hydrationGoalMl,
        currentValue: habit.hydrationMl,
        unitLabel: 'ml',
        coinReward: 40,
        isClaimed: habit.claimedMissionIds.contains('mission_hydration'),
      ),
      DailyMission(
        id: 'mission_steps',
        title: 'Langkah Aktif',
        subtitle: 'Capai $stepMissionTarget langkah harian',
        type: MissionType.steps,
        targetValue: stepMissionTarget,
        currentValue: habit.stepsCount,
        unitLabel: 'langkah',
        coinReward: 40,
        isClaimed: habit.claimedMissionIds.contains('mission_steps'),
      ),
      DailyMission(
        id: 'mission_workout',
        title: 'Gerak GPS',
        subtitle: 'Selesaikan 1 sesi olahraga (Lari, Sepeda, atau Jalan)',
        type: MissionType.workout,
        targetValue: 1,
        currentValue: habit.workoutsCompleted,
        unitLabel: 'sesi',
        coinReward: 60,
        isClaimed: habit.claimedMissionIds.contains('mission_workout'),
      ),
    ];
  }

  /// Evaluates daily streak progression and streak freeze consumption.
  StreakEvaluationResult evaluateDayRollover({
    required UserProfile user,
    required DailyHabitState habit,
  }) {
    final metHydration = habit.hydrationMl >= user.hydrationGoalMl;
    final metSteps = habit.stepsCount >= user.stepsGoal;
    final metWorkout = habit.workoutsCompleted >= 1;
    final targetMet = metHydration || metSteps || metWorkout;

    if (targetMet) {
      return StreakEvaluationResult(
        updatedUser: user.copyWith(streakDays: user.streakDays + 1),
        targetMet: true,
        usedFreeze: false,
        streakReset: false,
      );
    }

    if (user.streakDays > 0 && user.streakFreezeCount > 0) {
      return StreakEvaluationResult(
        updatedUser: user.copyWith(
          streakFreezeCount: user.streakFreezeCount - 1,
        ),
        targetMet: false,
        usedFreeze: true,
        streakReset: false,
      );
    }

    return StreakEvaluationResult(
      updatedUser: user.copyWith(streakDays: 0),
      targetMet: false,
      usedFreeze: false,
      streakReset: user.streakDays > 0,
    );
  }
}
