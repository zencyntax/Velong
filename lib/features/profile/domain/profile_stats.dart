import 'package:latlong2/latlong.dart';

import '../../../core/utils/format.dart';
import '../../tracker/domain/sport_type.dart';

enum StatsPeriod {
  weekly('Mingguan'),
  monthly('Bulanan'),
  yearly('Tahunan'),
  allTime('Semua');

  const StatsPeriod(this.label);
  final String label;
}

class WorkoutHistoryItem {
  const WorkoutHistoryItem({
    required this.id,
    required this.sport,
    required this.startedAt,
    required this.durationSec,
    required this.distanceMeters,
    required this.avgPaceSecPerKm,
    required this.calories,
    required this.sweatLossMl,
    required this.isMysteryRoute,
    required this.checkpointsClaimed,
    required this.routePoints,
  });

  final String id;
  final SportType sport;
  final DateTime startedAt;
  final int durationSec;
  final double distanceMeters;
  final double? avgPaceSecPerKm;
  final int calories;
  final int sweatLossMl;
  final bool isMysteryRoute;
  final int checkpointsClaimed;
  final List<LatLng> routePoints;
}

class PeriodStats {
  const PeriodStats({
    required this.sessions,
    required this.distanceMeters,
    required this.durationSec,
    required this.calories,
    required this.sweatLossMl,
  });

  final int sessions;
  final double distanceMeters;
  final int durationSec;
  final int calories;
  final int sweatLossMl;
}

DateTime? cutoffForPeriod(StatsPeriod period, DateTime now) {
  return switch (period) {
    StatsPeriod.weekly => VeloCalendar.weekStart(now),
    StatsPeriod.monthly => VeloCalendar.monthStart(now),
    StatsPeriod.yearly => DateTime(now.year, 1, 1),
    StatsPeriod.allTime => null,
  };
}

PeriodStats aggregateWorkoutsForPeriod(
  List<WorkoutHistoryItem> workouts,
  StatsPeriod period, {
  DateTime? now,
}) {
  final refNow = now ?? DateTime.now();
  final cutoff = cutoffForPeriod(period, refNow);

  var sessions = 0;
  var distance = 0.0;
  var duration = 0;
  var calories = 0;
  var sweat = 0;

  for (final w in workouts) {
    final local = w.startedAt.toLocal();
    if (cutoff != null && local.isBefore(cutoff)) continue;
    sessions++;
    distance += w.distanceMeters;
    duration += w.durationSec;
    calories += w.calories;
    sweat += w.sweatLossMl;
  }

  return PeriodStats(
    sessions: sessions,
    distanceMeters: distance,
    durationSec: duration,
    calories: calories,
    sweatLossMl: sweat,
  );
}
