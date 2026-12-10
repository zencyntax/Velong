import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/gamification/domain/streak_engine.dart';

void main() {
  group('StreakEngine', () {
    test('qualifies via training OR >=90% hydration + active recovery', () {
      expect(
        dayQualifies(const DayActivity(trainingDone: true, hydrationRatio: 0.2, recoveryDone: false)),
        isTrue,
      );
      expect(
        dayQualifies(const DayActivity(trainingDone: false, hydrationRatio: 0.92, recoveryDone: true)),
        isTrue,
      );
      expect(
        dayQualifies(const DayActivity(trainingDone: false, hydrationRatio: 0.95, recoveryDone: false)),
        isFalse,
      );
    });

    test('consumes Streak Shield automatically on missed day', () {
      final start = StreakState(
        current: 5,
        longest: 5,
        shields: 2,
        lastQualified: DateTime(2026, 12, 1),
      );
      final res = applyQualifiedDay(start, DateTime(2026, 12, 3));
      expect(res.shieldsUsed, 1);
      expect(res.wasReset, isFalse);
      expect(res.state.current, 6);
      expect(res.state.shields, 1);
    });

    test('resets to 1 when shields are insufficient', () {
      final start = StreakState(
        current: 5,
        longest: 5,
        shields: 0,
        lastQualified: DateTime(2026, 12, 1),
      );
      final res = applyQualifiedDay(start, DateTime(2026, 12, 3));
      expect(res.wasReset, isTrue);
      expect(res.state.current, 1);
      expect(res.state.longest, 5);
    });

    test('duo streak increments only when both qualify on the same day', () {
      var duo = const DuoState(current: 0);
      duo = applyDuoQualified(duo, isA: true, day: DateTime(2026, 12, 1));
      expect(duo.current, 0);
      duo = applyDuoQualified(duo, isA: false, day: DateTime(2026, 12, 1));
      expect(duo.current, 1);

      duo = applyDuoQualified(duo, isA: true, day: DateTime(2026, 12, 2));
      duo = applyDuoQualified(duo, isA: false, day: DateTime(2026, 12, 2));
      expect(duo.current, 2);
    });
  });
}
