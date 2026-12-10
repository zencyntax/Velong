import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/daily_missions_list.dart';
import '../widgets/hydration_tracker_card.dart';
import '../widgets/status_header.dart';
import '../widgets/steps_tracker_card.dart';
import '../widgets/streak_evolution_dialog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final homeState = ref.watch(homeProvider);
    final isOnline = ref.watch(connectivityProvider);

    final hydrationRatio = user.hydrationGoalMl <= 0
        ? 0.0
        : (homeState.habit.hydrationMl / user.hydrationGoalMl).clamp(0.0, 1.0);
    final stepsRatio = user.stepsGoal <= 0
        ? 0.0
        : (homeState.habit.stepsCount / user.stepsGoal).clamp(0.0, 1.0);
    final workoutRatio = homeState.habit.workoutsCompleted > 0 ? 1.0 : 0.0;
    final dailyScore =
        ((hydrationRatio + stepsRatio + workoutRatio) / 3.0).clamp(0.0, 1.0);
    final completedMissions =
        homeState.missions.where((m) => m.isCompleted).length;

    return Scaffold(
      body: SafeArea(
        child: VeloResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              StatusHeader(
                user: user,
                onTapFlame: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => StreakEvolutionDialog(user: user),
                  );
                },
              ),
              if (!isOnline) ...[
                const SizedBox(height: 14),
                const OfflineBanner(
                  message:
                      'Mode Offline aktif. Olahraga yang direkam akan tersimpan lokal.',
                ),
              ],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                  border: Border.all(color: palette.borderSubtle),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: Theme.of(context).textTheme.headlineMedium,
                              children: [
                                TextSpan(
                                  text: 'Skor ',
                                  style: TextStyle(color: palette.stepsText),
                                ),
                                const TextSpan(text: 'Harian'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completedMissions dari ${homeState.missions.length} misi selesai',
                            style: VeloTypography.tabularMetric(
                              Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CustomPaint(
                        painter: _ScoreRingPainter(
                          progress: dailyScore,
                          trackColor: palette.borderSubtle,
                          strokeColor: palette.stepsStroke,
                        ),
                        child: Center(
                          child: Text(
                            '${(dailyScore * 100).round()}%',
                            style: VeloTypography.tabularMetric(
                              Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              HydrationTrackerCard(
                currentMl: homeState.habit.hydrationMl,
                goalMl: user.hydrationGoalMl,
                onAdd: (ml) async {
                  await ref.read(homeProvider.notifier).addHydration(ml);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 4),
                        content: Text('+$ml ml air ditambahkan'),
                        action: SnackBarAction(
                          label: 'Batalkan',
                          textColor: palette.brandAccent,
                          onPressed: () {
                            ref
                                .read(homeProvider.notifier)
                                .correctHydration(ml);
                          },
                        ),
                      ),
                    );
                },
                onSubtract: (ml) {
                  ref.read(homeProvider.notifier).correctHydration(ml);
                },
              ),
              const SizedBox(height: 14),
              StepsTrackerCard(
                currentSteps: homeState.habit.stepsCount,
                goalSteps: user.stepsGoal,
                onSimulateSteps: () {
                  ref.read(homeProvider.notifier).addSteps(1000);
                },
              ),
              const SizedBox(height: 20),
              DailyMissionsList(
                missions: homeState.missions,
                onClaim: (mission) async {
                  final coins = await ref
                      .read(homeProvider.notifier)
                      .claimMission(mission.id);
                  if (coins > 0 && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Misi "${mission.title}" selesai. +$coins Koin diterima.',
                        ),
                      ),
                    );
                  }
                },
                onStartWorkout: () => context.go(RoutePaths.activity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({
    required this.progress,
    required this.trackColor,
    required this.strokeColor,
  });

  final double progress;
  final Color trackColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 6;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 8,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeColor != strokeColor;
}
