import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

class StitchTopBar extends StatelessWidget {
  const StitchTopBar({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    this.rightLabel,
    this.rightBadge,
    this.onBack,
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final String? rightLabel;
  final String? rightBadge;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final backButton = IconButton(
      onPressed: onBack ?? () => context.pop(),
      tooltip: 'Kembali',
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        backgroundColor: palette.surfaceElevated,
        foregroundColor: palette.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VeloTheme.radius),
          side: BorderSide(color: palette.borderSubtle),
        ),
      ),
      icon: const Icon(Icons.arrow_back_rounded, size: 20),
    );

    if (title != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Row(
          children: [
            backButton,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        backButton,
        if (rightBadge != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: palette.brandAccentContainer,
                borderRadius: BorderRadius.circular(VeloTheme.radius),
                border: Border.all(
                  color: palette.brandAccent.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                rightBadge!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.textPrimary,
                    ),
              ),
            ),
          ),
        ] else if (rightLabel != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              rightLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ],
    );
  }
}
