import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';

/// Compact Bento card matching Stitch AI `code (4).html` Daily Steps tracker.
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
    final estKm = (currentSteps * 0.00072).toStringAsFixed(2).replaceAll('.', ',');

    return VeloCard(
      onTap: onSimulateSteps,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numFmt.format(currentSteps),
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Text(
                      '/ ${numFmt.format(goalSteps)}',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.dustyPurpleSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.directions_walk_rounded,
                  color: palette.dustyPurpleLight,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: palette.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(palette.dustyPurpleLight),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Langkah · $estKm km',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VeloTypography.tabularMetric(
                    Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              Text(
                '+1rb',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.dustyPurpleLight,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
