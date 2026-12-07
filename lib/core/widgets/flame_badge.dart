import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';
import '../theme/velo_colors.dart';

/// Displays the user's current streak count and flame tier badge.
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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: tierColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tierColor.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: compact ? 16 : 18,
              color: tierColor,
            ),
            const SizedBox(width: 5),
            Text(
              '$streakDays Hari',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: tierColor,
                    fontSize: compact ? 12 : 13,
                  ),
            ),
            if (!compact) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tierColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tier.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: tierColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
