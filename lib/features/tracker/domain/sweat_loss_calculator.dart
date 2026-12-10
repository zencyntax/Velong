import 'sport_type.dart';

/// Estimated fluid lost as sweat during a workout, in ml.
///
/// Base rates (ml per kg body weight per hour) sit inside the ranges sports
/// science reports for moderate effort: running ~0.8-1.4 L/h for a 70 kg
/// adult, cycling a little lower, walking well below. Heat raises the rate
/// by 3.5% per degree above 24 C, capped so a hot day can add at most ~49%.
int calculateSweatLossMl({
  required SportType type,
  required int durationSec,
  required double distanceMeters,
  required double weightKg,
  double ambientTempC = 28.0,
}) {
  if (durationSec <= 0) return 0;
  final hours = durationSec / 3600.0;
  final baseRateMlPerKgHr = switch (type) {
    SportType.run => 11.5,
    SportType.ride => 9.0,
    SportType.walk => 5.5,
  };

  // Faster than typical effort sweats more; slower sweats less (+-20%).
  final typicalSpeed = switch (type) {
    SportType.run => 2.8, // ~6:00 /km
    SportType.ride => 5.5, // ~20 km/h
    SportType.walk => 1.4, // ~5 km/h
  };
  final speed = distanceMeters / durationSec;
  final intensity = (speed / typicalSpeed).clamp(0.8, 1.2);

  final tempFactor = 1.0 + ((ambientTempC - 24.0).clamp(-5.0, 14.0) * 0.035);
  final safeWeight = weightKg.clamp(30.0, 200.0);
  final raw = baseRateMlPerKgHr * safeWeight * hours * tempFactor * intensity;
  return raw.round().clamp(50, 3500);
}

/// Electrolyte drinks rehydrate better after heavy sweating, so they count
/// for 15% more once the day's sweat debt passes 500 ml.
int effectiveHydrationMl({
  required int volumeMl,
  required String drinkType,
  required int sweatDebtMl,
}) {
  if (drinkType == 'electrolyte' && sweatDebtMl >= 500) {
    return (volumeMl * 1.15).round();
  }
  return volumeMl;
}
