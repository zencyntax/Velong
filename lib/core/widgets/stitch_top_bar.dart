import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/velo_colors.dart';

/// Top bar matching Stitch AI auth screens: circular back button on the left
/// and either a muted text label or an amber/gold pill badge on the right.
class StitchTopBar extends StatelessWidget {
  const StitchTopBar({
    super.key,
    this.rightLabel,
    this.rightBadge,
    this.onBack,
  });

  final String? rightLabel;
  final String? rightBadge;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: onBack ?? () => context.pop(),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              shape: BoxShape.circle,
              border: Border.all(color: palette.borderSubtle),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: palette.textPrimary,
            ),
          ),
        ),
        if (rightBadge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: palette.brandContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              rightBadge!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: palette.onBrandContainer,
                  ),
            ),
          )
        else if (rightLabel != null)
          Text(
            rightLabel!,
            style: Theme.of(context).textTheme.labelMedium,
          ),
      ],
    );
  }
}
