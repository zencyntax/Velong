import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/tracker/domain/sport_type.dart';
import 'package:velo/features/tracker/domain/sweat_loss_calculator.dart';

void main() {
  group('SweatLossCalculator', () {
    test('scales sweat loss with sport type, weight, duration and heat', () {
      final runCool = calculateSweatLossMl(
        type: SportType.run,
        durationSec: 3600,
        distanceMeters: 10000,
        weightKg: 70,
        ambientTempC: 24,
      );
      final runHot = calculateSweatLossMl(
        type: SportType.run,
        durationSec: 3600,
        distanceMeters: 10000,
        weightKg: 70,
        ambientTempC: 34,
      );
      final walkCool = calculateSweatLossMl(
        type: SportType.walk,
        durationSec: 3600,
        distanceMeters: 5000,
        weightKg: 70,
        ambientTempC: 24,
      );

      expect(runHot, greaterThan(runCool));
      expect(runCool, greaterThan(walkCool));
      expect(runCool, inInclusiveRange(600, 1200));
    });

    test('electrolyte bonus applies when sweat debt >= 500ml', () {
      expect(
        effectiveHydrationMl(volumeMl: 600, drinkType: 'electrolyte', sweatDebtMl: 600),
        690,
      );
      expect(
        effectiveHydrationMl(volumeMl: 600, drinkType: 'electrolyte', sweatDebtMl: 200),
        600,
      );
    });
  });
}
