import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velo/core/theme/velo_theme.dart';
import 'package:velo/core/widgets/two_tone_headline.dart';
import 'package:velo/features/gamification/domain/streak_engine.dart';
import 'package:velo/features/hydration/domain/hydration_model.dart';
import 'package:velo/features/hydration/presentation/hydration_controller.dart';
import 'package:velo/features/hydrapet/domain/hydrapet_engine.dart';
import 'package:velo/features/hydrapet/presentation/hydrapet_card.dart';
import 'package:velo/features/readiness/domain/readiness_engine.dart';

void main() {
  testWidgets('TwoToneHeadline renders accent and rest text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildVeloTheme(),
        home: const Scaffold(
          body: TwoToneHeadline(accent: 'Velo', rest: 'Hari Ini'),
        ),
      ),
    );
    expect(find.text('Velo Hari Ini'), findsOneWidget);
  });

  testWidgets('HydraPetCard displays pet mood and remaining ml advice', (tester) async {
    final summary = DailySummaryState(
      day: DateTime(2026, 12, 10),
      hydration: const HydrationDay(baseTargetMl: 2000, sweatDebtMl: 400, consumedMl: 2000),
      dehydrationStatus: DehydrationStatus.optimal,
      readiness: computeReadiness(const ReadinessInput(
        yesterdayLoad: 20,
        todayStatus: DehydrationStatus.optimal,
        yesterdayHydrationRatio: 1.0,
      )),
      trainingDone: true,
      recoveryDone: true,
      streakQualified: true,
      consistencyPoints: 80,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hydraPetProvider.overrideWith((ref) async => const HydraPetRecord(
                petName: 'Tirta',
                species: PetSpecies.tirta,
                level: 1,
                xp: 0,
                equippedGear: [],
              )),
        ],
        child: MaterialApp(
          theme: buildVeloTheme(),
          home: Scaffold(
            body: HydraPetCard(
              summary: summary,
              streakView: const StreakView(9, StreakPhase.securedToday),
              shields: 2,
              longestStreak: 9,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tirta'), findsOneWidget);
    expect(find.text('Remaja'), findsOneWidget);
    expect(find.text('9 Hari Streak'), findsOneWidget);
    expect(find.text('2 Shield'), findsOneWidget);
  });
}
