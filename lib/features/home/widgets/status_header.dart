import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/flame_badge.dart';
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
            color: palette.surfaceElevated,
            shape: BoxShape.circle,
            border: Border.all(color: palette.borderSubtle),
          ),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: Theme.of(context).textTheme.titleMedium,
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
        FlameBadge(
          streakDays: user.streakDays,
          compact: true,
          onTap: onTapFlame,
        ),
        const SizedBox(width: 6),
        Semantics(
          label: 'Saldo ${numFmt.format(user.coins)} koin',
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: BorderRadius.circular(VeloTheme.radius),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.monetization_on_rounded,
                  size: 18,
                  color: palette.amberText,
                ),
                const SizedBox(width: 4),
                Text(
                  numFmt.format(user.coins),
                  style: VeloTypography.tabularMetric(
                    Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: palette.amberText,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
