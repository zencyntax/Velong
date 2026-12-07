import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:velo/core/storage/local_prefs.dart';
import 'package:velo/data/models/daily_habit_model.dart';
import 'package:velo/data/models/user_model.dart';
import 'package:velo/data/repositories/habit_repository.dart';

void main() {
  late HabitRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repo = HabitRepository(LocalPrefs(prefs));
  });

  test('FlameTier maps streak days accurately', () {
    expect(FlameTier.fromStreak(0), FlameTier.none);
    expect(FlameTier.fromStreak(1), FlameTier.spark);
    expect(FlameTier.fromStreak(6), FlameTier.spark);
    expect(FlameTier.fromStreak(7), FlameTier.blaze);
    expect(FlameTier.fromStreak(13), FlameTier.blaze);
    expect(FlameTier.fromStreak(14), FlameTier.inferno);
    expect(FlameTier.fromStreak(29), FlameTier.inferno);
    expect(FlameTier.fromStreak(30), FlameTier.legend);
  });

  test('Streak increments +1 when at least one daily target is met', () {
    const user = UserProfile(
      id: 'u1',
      name: 'Raka',
      email: 'raka@velo.app',
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 5,
      streakFreezeCount: 1,
    );
    const habit = DailyHabitState(
      dateKey: '2026-12-03',
      hydrationMl: 2000,
      stepsCount: 1200,
    );

    final result = repo.evaluateDayRollover(user: user, habit: habit);
    expect(result.targetMet, isTrue);
    expect(result.usedFreeze, isFalse);
    expect(result.updatedUser.streakDays, 6);
    expect(result.updatedUser.streakFreezeCount, 1);
  });

  test('Streak freeze is consumed when daily targets are missed', () {
    const user = UserProfile(
      id: 'u1',
      name: 'Raka',
      email: 'raka@velo.app',
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 7,
      streakFreezeCount: 2,
    );
    const habit = DailyHabitState(
      dateKey: '2026-12-03',
      hydrationMl: 500,
      stepsCount: 1000,
      workoutsCompleted: 0,
    );

    final result = repo.evaluateDayRollover(user: user, habit: habit);
    expect(result.targetMet, isFalse);
    expect(result.usedFreeze, isTrue);
    expect(result.streakReset, isFalse);
    expect(result.updatedUser.streakDays, 7);
    expect(result.updatedUser.streakFreezeCount, 1);
  });

  test('Streak resets to 0 when targets missed and freeze stock is empty', () {
    const user = UserProfile(
      id: 'u1',
      name: 'Raka',
      email: 'raka@velo.app',
      streakDays: 7,
      streakFreezeCount: 0,
    );
    const habit = DailyHabitState(dateKey: '2026-12-03');

    final result = repo.evaluateDayRollover(user: user, habit: habit);
    expect(result.targetMet, isFalse);
    expect(result.usedFreeze, isFalse);
    expect(result.streakReset, isTrue);
    expect(result.updatedUser.streakDays, 0);
  });
}
