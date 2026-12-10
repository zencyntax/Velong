/// Dehydration risk shown on Home and used by HydraPet and readiness.
enum DehydrationStatus {
  optimal('optimal', 'Terhidrasi baik'),
  mildlyThirsty('mildly_thirsty', 'Mulai haus'),
  dehydrated('dehydrated', 'Butuh cairan');

  const DehydrationStatus(this.code, this.label);
  final String code;
  final String label;

  static DehydrationStatus fromCode(String? code) => DehydrationStatus.values
      .firstWhere((s) => s.code == code, orElse: () => DehydrationStatus.optimal);
}

/// Hydration model for one day.
///
/// The goal is the user's base intake plus whatever sweat debt today's
/// workouts produced. Status compares what was drunk with what a steady
/// drinker would have had by this hour (07:00 to 21:00 window), so being
/// at 40% at 10:00 is fine but 40% at 18:00 is not.
class HydrationDay {
  const HydrationDay({
    required this.baseTargetMl,
    required this.sweatDebtMl,
    required this.consumedMl,
  });

  final int baseTargetMl;
  final int sweatDebtMl;
  final int consumedMl;

  static const int wakeHour = 7;
  static const int windowHours = 14;

  int get targetMl => baseTargetMl + sweatDebtMl;

  double get ratio => targetMl <= 0 ? 1 : consumedMl / targetMl;

  int get remainingMl => (targetMl - consumedMl).clamp(0, 1 << 30);

  /// Share of the daily target a steady drinker would have reached by [now].
  static double expectedShareAt(DateTime now) {
    final hours = now.hour + now.minute / 60.0 - wakeHour;
    return (hours / windowHours).clamp(0.0, 1.0);
  }

  DehydrationStatus statusAt(DateTime now) {
    if (consumedMl >= targetMl) return DehydrationStatus.optimal;
    final expected = targetMl * expectedShareAt(now);
    // Early morning: nothing is expected yet, so nobody is behind.
    if (expected < 250) return DehydrationStatus.optimal;
    final pace = consumedMl / expected;
    if (pace >= 0.85) return DehydrationStatus.optimal;
    if (pace >= 0.6) return DehydrationStatus.mildlyThirsty;
    return DehydrationStatus.dehydrated;
  }
}
