import 'dart:math' as math;

/// Daily consistency points, 0-100. Weights follow the PRD:
/// 40% training, 35% hydration, 25% daily missions. A week sums to 700.
int dailyConsistencyPoints({
  required bool trainingDone,
  required double hydrationRatio,
  required int dailyMissionsCompleted,
  required int dailyMissionsTotal,
}) {
  final training = trainingDone ? 40.0 : 0.0;
  final hydration = 35.0 * hydrationRatio.clamp(0.0, 1.0);
  final missions = dailyMissionsTotal <= 0
      ? 0.0
      : 25.0 * (dailyMissionsCompleted / dailyMissionsTotal).clamp(0.0, 1.0);
  return (training + hydration + missions).round();
}

/// League tiers in promotion order.
enum LeagueTier {
  bronze('bronze', 'Perunggu'),
  silver('silver', 'Perak'),
  gold('gold', 'Emas'),
  platinum('platinum', 'Platinum'),
  diamond('diamond', 'Berlian');

  const LeagueTier(this.code, this.label);
  final String code;
  final String label;

  static LeagueTier fromCode(String? code) =>
      LeagueTier.values.firstWhere((t) => t.code == code, orElse: () => LeagueTier.bronze);
}

/// Level curve: level n needs 40 x (n-1)^2 XP. Level 2 at 40 XP, level 5 at
/// 640, level 10 at 3240, so early levels come quickly and later ones slow.
int levelForXp(int xp) => math.sqrt(math.max(0, xp) / 40).floor() + 1;

int xpForLevel(int level) => 40 * (level - 1) * (level - 1);

/// Progress 0-1 from the current level to the next.
double levelProgress(int xp) {
  final level = levelForXp(xp);
  final start = xpForLevel(level);
  final end = xpForLevel(level + 1);
  return ((xp - start) / (end - start)).clamp(0.0, 1.0);
}
