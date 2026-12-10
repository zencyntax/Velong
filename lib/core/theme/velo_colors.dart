import 'package:flutter/material.dart';

/// Color tokens from DESIGN.md.
///
/// Each chromatic color codes one domain so the meaning stays stable across
/// screens. Contrast is measured in test/core/contrast_test.dart: colors that
/// fail 4.5:1 on white are only used for fills, icons and large numerals,
/// never for small text.
abstract final class VeloColors {
  // Surfaces and text.
  static const paperWhite = Color(0xFFFFFFFF);
  static const fog = Color(0xFFF5F5F5);
  static const graphite = Color(0xFF2F2F2F);
  static const charcoal = Color(0xFF000000);

  /// Secondary text. A neutral tint of Graphite (not a new chromatic color),
  /// chosen to keep 4.5:1 on both Paper White and Fog.
  static const graphiteSoft = Color(0xFF666666);

  /// Hairline dividers inside cards.
  static const hairline = Color(0xFFE6E6E6);

  // Movement: workouts, streak flame, the record button.
  static const emberOrange = Color(0xFFFF5406);

  // Warning: dehydration, stop/finish actions.
  static const signalRedOrange = Color(0xFFFF3400);

  // Positive: completed missions, optimal state. Fill/icon only.
  static const verdantGreen = Color(0xFF00B33F);

  // Hydration fills (rings, water level). Fill/icon only.
  static const skyBlue = Color(0xFF00A9DD);

  // Hydration words in large headlines (passes 3:1 at 24px+).
  static const electricBlue = Color(0xFF0099F9);

  static const mistBlue = Color(0xFF72A2C5);

  // XP, leagues, weekly missions.
  static const plum = Color(0xFFBD4BE5);

  // Mystery Route and exploration. Safe for small text.
  static const iris = Color(0xFF5856DE);

  // Deep warm data text (pace labels, chart labels). Safe for small text.
  static const amber = Color(0xFF945300);

  static const alertRed = Color(0xFFFF001E);

  /// Signal Red-Orange darkened for small warning/error text, where the base
  /// tone fails 4.5:1 on white.
  static const signalDeep = Color(0xFFC42800);
}
