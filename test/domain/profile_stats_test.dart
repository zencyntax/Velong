import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/profile/domain/profile_stats.dart';
import 'package:velo/features/tracker/domain/sport_type.dart';

void main() {
  test('aggregates workouts for weekly, monthly, yearly and all-time periods', () {
    // Thursday Dec 10, 2026
    final now = DateTime(2026, 12, 10, 12, 0);
    final workouts = [
      // This week (Dec 9)
      WorkoutHistoryItem(
        id: 'w1',
        sport: SportType.run,
        startedAt: DateTime(2026, 12, 9, 7, 0),
        durationSec: 1800,
        distanceMeters: 5000,
        avgPaceSecPerKm: 360,
        calories: 350,
        sweatLossMl: 450,
        isMysteryRoute: false,
        checkpointsClaimed: 0,
        routePoints: const [],
      ),
      // Earlier this month (Dec 2)
      WorkoutHistoryItem(
        id: 'w2',
        sport: SportType.ride,
        startedAt: DateTime(2026, 12, 2, 7, 0),
        durationSec: 3600,
        distanceMeters: 15000,
        avgPaceSecPerKm: 240,
        calories: 500,
        sweatLossMl: 600,
        isMysteryRoute: false,
        checkpointsClaimed: 0,
        routePoints: const [],
      ),
      // Earlier this year (Oct 15)
      WorkoutHistoryItem(
        id: 'w3',
        sport: SportType.walk,
        startedAt: DateTime(2026, 10, 15, 7, 0),
        durationSec: 2400,
        distanceMeters: 3000,
        avgPaceSecPerKm: 800,
        calories: 180,
        sweatLossMl: 200,
        isMysteryRoute: false,
        checkpointsClaimed: 0,
        routePoints: const [],
      ),
      // Last year (Nov 2025)
      WorkoutHistoryItem(
        id: 'w4',
        sport: SportType.run,
        startedAt: DateTime(2025, 11, 10, 7, 0),
        durationSec: 1200,
        distanceMeters: 2500,
        avgPaceSecPerKm: 480,
        calories: 200,
        sweatLossMl: 300,
        isMysteryRoute: false,
        checkpointsClaimed: 0,
        routePoints: const [],
      ),
    ];

    final weekly = aggregateWorkoutsForPeriod(workouts, StatsPeriod.weekly, now: now);
    expect(weekly.sessions, 1);
    expect(weekly.distanceMeters, 5000);

    final monthly = aggregateWorkoutsForPeriod(workouts, StatsPeriod.monthly, now: now);
    expect(monthly.sessions, 2);
    expect(monthly.distanceMeters, 20000);

    final yearly = aggregateWorkoutsForPeriod(workouts, StatsPeriod.yearly, now: now);
    expect(yearly.sessions, 3);
    expect(yearly.distanceMeters, 23000);

    final allTime = aggregateWorkoutsForPeriod(workouts, StatsPeriod.allTime, now: now);
    expect(allTime.sessions, 4);
    expect(allTime.distanceMeters, 25500);
  });
}
