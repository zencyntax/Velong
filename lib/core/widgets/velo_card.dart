import 'package:flutter/material.dart';

import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

/// Flat rounded surface. Fog on white pages, white when nested inside Fog.
class VeloCard extends StatelessWidget {
  const VeloCard({
    super.key,
    required this.child,
    this.color = VeloColors.fog,
    this.padding = const EdgeInsets.all(VeloSpace.l),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: VeloRadius.all),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// Small label + big number. The number carries the meaning; color only
/// reinforces it.
class MetricBlock extends StatelessWidget {
  const MetricBlock({
    super.key,
    required this.value,
    required this.label,
    this.unit,
    this.valueStyle = VeloText.metric,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final String value;
  final String label;
  final String? unit;
  final TextStyle valueStyle;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: value, style: valueStyle),
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: VeloText.label.copyWith(color: VeloColors.graphiteSoft),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: VeloText.caption),
        ],
      ),
    );
  }
}

/// Rounded tag. Used only where it marks real state (visibility, tier, mood).
class VeloTag extends StatelessWidget {
  const VeloTag({
    super.key,
    required this.label,
    this.background = VeloColors.paperWhite,
    this.foreground = VeloColors.graphite,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: VeloRadius.all),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(label, style: VeloText.caption.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

/// Section title used between groups on long screens.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: VeloSpace.m),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: VeloText.headingSm),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
