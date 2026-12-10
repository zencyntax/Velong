import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';

class StepsTrackerCard extends StatelessWidget {
  const StepsTrackerCard({
    super.key,
    required this.currentSteps,
    required this.goalSteps,
    required this.onSimulateSteps,
  });

  final int currentSteps;
  final int goalSteps;
  final VoidCallback onSimulateSteps;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final numFmt = NumberFormat.decimalPattern('id');
    final progress =
        goalSteps <= 0 ? 0.0 : (currentSteps / goalSteps).clamp(0.0, 1.0);
    final estKm =
        (currentSteps * 0.00072).toStringAsFixed(2).replaceAll('.', ',');

    return VeloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.stepsContainer,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Icon(
                  Icons.directions_walk_rounded,
                  color: palette.stepsText,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Langkah Harian',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${numFmt.format(currentSteps)} / ${numFmt.format(goalSteps)} · $estKm km',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: onSimulateSteps,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  foregroundColor: palette.stepsText,
                ),
                child: const Text('+1.000'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(VeloTheme.radius),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: palette.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(palette.stepsStroke),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
