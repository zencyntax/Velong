import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../data/models/user_model.dart';

class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.user,
    this.onTapFlame,
  });

  final UserProfile user;
  final VoidCallback? onTapFlame;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final numFmt = NumberFormat.decimalPattern('id');

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: palette.dustyPurpleSoft,
            shape: BoxShape.circle,
            border: Border.all(color: palette.dustyPurple),
          ),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: palette.heroLavenderCard,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onTapFlame,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: palette.coinGold,
                ),
                const SizedBox(width: 4),
                Text(
                  '${user.streakDays}',
                  style: VeloTypography.tabularMetric(
                    Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: palette.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: palette.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.monetization_on_rounded,
                size: 16,
                color: palette.coinGold,
              ),
              const SizedBox(width: 4),
              Text(
                numFmt.format(user.coins),
                style: VeloTypography.tabularMetric(
                  Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.coinGold,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
