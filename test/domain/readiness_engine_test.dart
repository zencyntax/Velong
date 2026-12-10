import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/hydration/domain/hydration_model.dart';
import 'package:velo/features/readiness/domain/readiness_engine.dart';

void main() {
  test('recommends recovery when high yesterday load coincides with dehydration', () {
    final result = computeReadiness(const ReadinessInput(
      yesterdayLoad: 120,
      todayStatus: DehydrationStatus.dehydrated,
      yesterdayHydrationRatio: 0.6,
    ));

    expect(result.score, lessThan(ReadinessResult.recoveryThreshold));
    expect(result.recoveryRecommended, isTrue);
  });

  test('reports ready when rested and optimally hydrated', () {
    final result = computeReadiness(const ReadinessInput(
      yesterdayLoad: 30,
      todayStatus: DehydrationStatus.optimal,
      yesterdayHydrationRatio: 1.0,
    ));

    expect(result.score, greaterThanOrEqualTo(75));
    expect(result.recoveryRecommended, isFalse);
  });
}
