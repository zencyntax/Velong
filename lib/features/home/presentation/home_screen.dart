import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../gamification/domain/streak_engine.dart';
import '../../hydration/domain/hydration_model.dart';
import '../../hydration/presentation/hydration_controller.dart';
import '../../hydrapet/domain/hydrapet_engine.dart';
import '../../hydrapet/presentation/hydrapet_card.dart';
import '../../profile/presentation/profile_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onGoTrack});

  final VoidCallback onGoTrack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final summaryAsync = ref.watch(dailySummaryProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref.read(syncServiceProvider).flushQueue();
            ref.invalidate(profileProvider);
            ref.invalidate(dailySummaryProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(VeloSpace.l),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TwoToneHeadline(
                      accent: 'Velo',
                      rest: profileAsync.value?.displayName ?? 'Hari Ini',
                      accentColor: VeloColors.emberOrange,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Profil',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
                      );
                    },
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: VeloSpace.l),
              summaryAsync.when(
                loading: () => const LoadingState(what: 'ringkasan hari ini'),
                error: (e, _) => ErrorState(
                  what: 'ringkasan hari ini',
                  error: e,
                  onRetry: () => ref.invalidate(dailySummaryProvider),
                ),
                data: (summary) {
                  final profile = profileAsync.value;
                  final streakState = StreakState(
                    current: profile?.currentStreak ?? 0,
                    longest: profile?.longestStreak ?? 0,
                    shields: profile?.streakShields ?? 0,
                    lastQualified: profile?.lastQualifiedDate,
                  );
                  final streakView = viewStreak(streakState, DateTime.now());
                  final pet = ref.watch(hydraPetProvider).value;
                  if (pet != null) {
                    final mood = computePetMood(PetInput(
                      hydrationRatio: summary.hydration.ratio,
                      status: summary.dehydrationStatus,
                      readinessScore: summary.readiness.score,
                      workoutDoneToday: summary.trainingDone,
                      recoveryDoneToday: summary.recoveryDone,
                      now: DateTime.now(),
                    ));
                    syncHomeWidgetSnapshot(
                      petName: pet.petName,
                      mood: mood,
                      streakDays: streakView.displayCount,
                      consumedMl: summary.hydration.consumedMl,
                      targetMl: summary.hydration.targetMl,
                    );
                  }

                  final statusColor = switch (summary.dehydrationStatus) {
                    DehydrationStatus.optimal => VeloColors.verdantGreen,
                    DehydrationStatus.mildlyThirsty => VeloColors.emberOrange,
                    DehydrationStatus.dehydrated => VeloColors.signalRedOrange,
                  };

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HydraPetCard(summary: summary),
                      const SizedBox(height: VeloSpace.m),
                      VeloCard(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: VeloColors.emberOrange,
                              size: 36,
                            ),
                            const SizedBox(width: VeloSpace.m),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${streakView.displayCount} Hari Streak',
                                    style: VeloText.subheading,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(streakView.message, style: VeloText.caption),
                                ],
                              ),
                            ),
                            VeloTag(
                              label: '${streakState.shields} Shield',
                              background: VeloColors.paperWhite,
                              icon: Icons.shield_outlined,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VeloSpace.m),
                      VeloCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text('Hidrasi & Sweat Debt', style: VeloText.subheading),
                                ),
                                VeloTag(
                                  label: summary.dehydrationStatus.label,
                                  background: VeloColors.paperWhite,
                                  foreground: statusColor == VeloColors.signalRedOrange
                                      ? VeloColors.signalDeep
                                      : VeloColors.graphite,
                                ),
                              ],
                            ),
                            const SizedBox(height: VeloSpace.m),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                MetricBlock(
                                  value: VeloFormat.number(summary.hydration.consumedMl),
                                  unit: 'ml',
                                  label: 'Tercatat',
                                ),
                                MetricBlock(
                                  value: VeloFormat.number(summary.hydration.targetMl),
                                  unit: 'ml',
                                  label: summary.hydration.sweatDebtMl > 0
                                      ? 'Target (+${summary.hydration.sweatDebtMl} keringat)'
                                      : 'Target Harian',
                                ),
                              ],
                            ),
                            const SizedBox(height: VeloSpace.m),
                            ClipRRect(
                              borderRadius: VeloRadius.all,
                              child: LinearProgressIndicator(
                                value: summary.hydration.ratio.clamp(0.0, 1.0),
                                minHeight: 12,
                                color: VeloColors.skyBlue,
                                backgroundColor: VeloColors.paperWhite,
                              ),
                            ),
                            const SizedBox(height: VeloSpace.m),
                            Wrap(
                              spacing: VeloSpace.s,
                              runSpacing: VeloSpace.s,
                              children: [
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(hydrationControllerProvider)
                                      .logDrink(volumeMl: 250, drinkType: 'water'),
                                  child: const Text('+250 ml'),
                                ),
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(hydrationControllerProvider)
                                      .logDrink(volumeMl: 500, drinkType: 'water'),
                                  child: const Text('+500 ml'),
                                ),
                                OutlinedButton(
                                  onPressed: () => ref
                                      .read(hydrationControllerProvider)
                                      .logDrink(volumeMl: 600, drinkType: 'electrolyte'),
                                  child: const Text('+600 ml Elektrolit'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VeloSpace.m),
                      VeloCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text('Kesiapan Tubuh', style: VeloText.subheading),
                                ),
                                Text(
                                  '${summary.readiness.score}/100',
                                  style: VeloText.headingSm.copyWith(
                                    color: summary.readiness.recoveryRecommended
                                        ? VeloColors.signalDeep
                                        : VeloColors.verdantGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: VeloSpace.s),
                            Text(summary.readiness.headline, style: VeloText.label),
                            const SizedBox(height: 4),
                            Text(
                              summary.readiness.advice,
                              style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VeloSpace.l),
                      FilledButton.icon(
                        onPressed: onGoTrack,
                        icon: const Icon(Icons.directions_run_rounded),
                        label: const Text('Mulai Tracking Olahraga'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
