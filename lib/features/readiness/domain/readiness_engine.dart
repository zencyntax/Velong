import '../../hydration/domain/hydration_model.dart';

/// Inputs the readiness score is built from.
class ReadinessInput {
  const ReadinessInput({
    required this.yesterdayLoad,
    required this.todayStatus,
    required this.yesterdayHydrationRatio,
  });

  /// Sum over yesterday's workouts of minutes x sport load factor.
  final double yesterdayLoad;

  /// Today's dehydration status at the moment of scoring.
  final DehydrationStatus todayStatus;

  /// How much of yesterday's hydration goal was reached (1.0 = goal met).
  final double yesterdayHydrationRatio;
}

class ReadinessResult {
  const ReadinessResult(this.score, this.loadPenalty, this.hydrationPenalty);

  final int score;
  final int loadPenalty;
  final int hydrationPenalty;

  /// Below this the app swaps hard missions for recovery missions.
  static const int recoveryThreshold = 45;

  bool get recoveryRecommended => score < recoveryThreshold;

  String get headline {
    if (score >= 75) return 'Siap gas';
    if (score >= recoveryThreshold) return 'Cukup siap';
    return 'Waktunya pemulihan';
  }

  String get advice {
    if (recoveryRecommended) {
      return 'Beban kemarin tinggi atau cairan kurang. Hari ini cukup jalan santai '
          'dan kejar target minum, streak tetap aman.';
    }
    if (hydrationPenalty > 0) {
      return 'Tubuh siap bergerak, tapi minum dulu sebelum mulai.';
    }
    return 'Beban dan cairan seimbang. Hari yang baik untuk sesi utama.';
  }
}

/// Score 0-100. A 120 load-minute day (two hours of easy running) costs 40
/// points; being dehydrated costs up to 30; finishing yesterday under 70% of
/// the hydration goal costs another 10.
ReadinessResult computeReadiness(ReadinessInput input) {
  final loadPenalty = (input.yesterdayLoad / 120.0 * 40.0).clamp(0.0, 45.0).round();
  var hydrationPenalty = switch (input.todayStatus) {
    DehydrationStatus.optimal => 0,
    DehydrationStatus.mildlyThirsty => 15,
    DehydrationStatus.dehydrated => 30,
  };
  if (input.yesterdayHydrationRatio < 0.7) hydrationPenalty += 10;
  final score = (100 - loadPenalty - hydrationPenalty).clamp(0, 100);
  return ReadinessResult(score, loadPenalty, hydrationPenalty);
}
