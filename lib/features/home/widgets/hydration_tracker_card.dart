import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';

/// Compact Bento card matching Stitch AI `code (4).html` Hydration tracker.
class HydrationTrackerCard extends StatelessWidget {
  const HydrationTrackerCard({
    super.key,
    required this.currentMl,
    required this.goalMl,
    required this.onAdd,
    required this.onSubtract,
  });

  final int currentMl;
  final int goalMl;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onSubtract;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final numFmt = NumberFormat.decimalPattern('id');
    final progress = goalMl <= 0 ? 0.0 : (currentMl / goalMl).clamp(0.0, 1.0);

    return VeloCard(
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
                      numFmt.format(currentMl),
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Text(
                      '/ ${numFmt.format(goalMl)} ml',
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
                  color: palette.hydrationContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: palette.hydrationAccent,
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
                  valueColor: AlwaysStoppedAnimation(palette.hydrationAccent),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _BentoButton(
                  label: '+250',
                  textColor: palette.hydrationAccent,
                  bgColor: palette.surfaceElevated,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onAdd(250);
                  },
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _BentoButton(
                  label: '+500',
                  textColor: palette.hydrationAccent,
                  bgColor: palette.surfaceElevated,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onAdd(500);
                  },
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: currentMl > 0
                    ? () {
                        HapticFeedback.selectionClick();
                        onSubtract(250);
                      }
                    : null,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '-',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: currentMl > 0
                              ? palette.textSecondary
                              : palette.textSecondary.withValues(alpha: 0.35),
                        ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BentoButton extends StatelessWidget {
  const _BentoButton({
    required this.label,
    required this.textColor,
    required this.bgColor,
    required this.onTap,
  });

  final String label;
  final Color textColor;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: VeloTypography.tabularMetric(
            Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }
}
