import 'package:flutter/material.dart';

import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

/// DESIGN.md's signature headline: the outcome word in one accent, the rest
/// in Graphite. The accent phrase is always the shorter one.
class TwoToneHeadline extends StatelessWidget {
  const TwoToneHeadline({
    super.key,
    required this.accent,
    required this.rest,
    this.accentColor = VeloColors.emberOrange,
    this.style = VeloText.heading,
    this.accentFirst = true,
    this.textAlign = TextAlign.start,
  });

  final String accent;
  final String rest;
  final Color accentColor;
  final TextStyle style;
  final bool accentFirst;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final accentSpan = TextSpan(
      text: accent,
      style: style.copyWith(color: accentColor),
    );
    final restSpan = TextSpan(
      text: rest,
      style: style.copyWith(color: VeloColors.graphite),
    );
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          children: accentFirst
              ? [accentSpan, const TextSpan(text: ' '), restSpan]
              : [restSpan, const TextSpan(text: ' '), accentSpan],
        ),
        textAlign: textAlign,
      ),
    );
  }
}
