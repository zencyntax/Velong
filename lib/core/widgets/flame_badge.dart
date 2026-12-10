import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';
import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

class FlameBadge extends StatelessWidget {
  const FlameBadge({
    super.key,
    required this.streakDays,
    this.compact = false,
    this.onTap,
  });

  final int streakDays;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final tier = FlameTier.fromStreak(streakDays);
    final tierColor = tier.color(palette);

    return Semantics(
      button: onTap != null,
      label: 'Streak $streakDays hari, tier ${tier.label}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(VeloTheme.radius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(VeloTheme.radius),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: tierColor,
              ),
              const SizedBox(width: 6),
              Text(
                '$streakDays Hari',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              if (!compact) ...[
                const SizedBox(width: 8),
                Text(
                  tier.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: tierColor,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
