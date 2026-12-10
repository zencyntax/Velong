import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';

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
    final pct = (progress * 100).round();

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
                  color: palette.hydrationContainer,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: palette.hydrationText,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hidrasi Hari Ini',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${numFmt.format(currentMl)} / ${numFmt.format(goalMl)} ml',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: VeloTypography.tabularMetric(
                  Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: palette.hydrationText,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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
                  valueColor: AlwaysStoppedAnimation(palette.hydrationStroke),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _WaterActionChip(
                label: '+250 ml',
                fgColor: palette.hydrationText,
                bgColor: palette.hydrationContainer,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onAdd(250);
                },
              ),
              _WaterActionChip(
                label: '+500 ml',
                fgColor: palette.hydrationText,
                bgColor: palette.hydrationContainer,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  onAdd(500);
                },
              ),
              _WaterActionChip(
                label: 'Koreksi -250',
                fgColor: palette.textSecondary,
                bgColor: palette.surfaceElevated,
                onTap: currentMl > 0
                    ? () {
                        HapticFeedback.selectionClick();
                        onSubtract(250);
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterActionChip extends StatelessWidget {
  const _WaterActionChip({
    required this.label,
    required this.fgColor,
    required this.bgColor,
    required this.onTap,
  });

  final String label;
  final Color fgColor;
  final Color bgColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeloTheme.radius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 76),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(VeloTheme.radius),
            border: Border.all(
              color: onTap != null
                  ? fgColor.withValues(alpha: 0.25)
                  : palette.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: VeloTypography.tabularMetric(
              Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: onTap != null
                        ? fgColor
                        : palette.textSecondary.withValues(alpha: 0.45),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
