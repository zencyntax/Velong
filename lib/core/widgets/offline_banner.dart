import 'package:flutter/material.dart';

import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: palette.amberContainer,
          borderRadius: BorderRadius.circular(VeloTheme.radius),
          border: Border.all(color: palette.amberText.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 20,
              color: palette.amberText,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.textPrimary,
                    ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: palette.amberText,
                  minimumSize: const Size(44, 44),
                ),
                child: Text(actionLabel!),
              ),
          ],
        ),
      ),
    );
  }
}
