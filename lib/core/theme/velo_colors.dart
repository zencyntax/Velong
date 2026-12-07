import 'package:flutter/material.dart';

/// Semantic color palette matching the Stitch AI Velo design system.
@immutable
class VeloPalette extends ThemeExtension<VeloPalette> {
  const VeloPalette({
    required this.bgPrimary,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.brandContainer,
    required this.onBrandContainer,
    required this.dustyPurple,
    required this.dustyPurpleLight,
    required this.dustyPurpleSoft,
    required this.heroLavenderCard,
    required this.heroInk,
    required this.heroSubtext,
    required this.hydrationAccent,
    required this.hydrationContainer,
    required this.stepsAccent,
    required this.stepsContainer,
    required this.coinGold,
    required this.freezeIce,
    required this.offlineAmber,
    required this.dangerRed,
    required this.flameTier1,
    required this.flameTier2,
    required this.flameTier3,
    required this.flameTier4,
  });

  final Color bgPrimary;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color brandContainer;
  final Color onBrandContainer;
  final Color dustyPurple;
  final Color dustyPurpleLight;
  final Color dustyPurpleSoft;
  final Color heroLavenderCard;
  final Color heroInk;
  final Color heroSubtext;
  final Color hydrationAccent;
  final Color hydrationContainer;
  final Color stepsAccent;
  final Color stepsContainer;
  final Color coinGold;
  final Color freezeIce;
  final Color offlineAmber;
  final Color dangerRed;
  final Color flameTier1;
  final Color flameTier2;
  final Color flameTier3;
  final Color flameTier4;

  static const light = VeloPalette(
    bgPrimary: Color(0xFFF8FAFC),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF1F5F9),
    borderSubtle: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    brandPrimary: Color(0xFF785A00),
    onBrandPrimary: Color(0xFFFFFFFF),
    brandContainer: Color(0xFFFFEFD4),
    onBrandContainer: Color(0xFF251A00),
    dustyPurple: Color(0xFF685B78),
    dustyPurpleLight: Color(0xFFB5A5C6),
    dustyPurpleSoft: Color(0xFFF8EDFF),
    heroLavenderCard: Color(0xFFF8EDFF),
    heroInk: Color(0xFF1E1E24),
    heroSubtext: Color(0xFF685B78),
    hydrationAccent: Color(0xFF0EA5E9),
    hydrationContainer: Color(0xFFE5F2FF),
    stepsAccent: Color(0xFF34D399),
    stepsContainer: Color(0xFFF8EDFF),
    coinGold: Color(0xFFF2C14E),
    freezeIce: Color(0xFF22D3EE),
    offlineAmber: Color(0xFFFA9129),
    dangerRed: Color(0xFFEF4444),
    flameTier1: Color(0xFFF2C14E),
    flameTier2: Color(0xFFF59E0B),
    flameTier3: Color(0xFFEC4899),
    flameTier4: Color(0xFFB5A5C6),
  );

  static const dark = VeloPalette(
    bgPrimary: Color(0xFF1E1E24),
    surfaceCard: Color(0xFF28282E),
    surfaceElevated: Color(0xFF34343D),
    borderSubtle: Color(0xFF42424E),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA9A6B5),
    brandPrimary: Color(0xFFF2C14E),
    onBrandPrimary: Color(0xFF1E1E24),
    brandContainer: Color(0xFF3F2E00),
    onBrandContainer: Color(0xFFFFDF9D),
    dustyPurple: Color(0xFF685B78),
    dustyPurpleLight: Color(0xFFB5A5C6),
    dustyPurpleSoft: Color(0xFF372B46),
    heroLavenderCard: Color(0xFFF8EDFF),
    heroInk: Color(0xFF1E1E24),
    heroSubtext: Color(0xFF685B78),
    hydrationAccent: Color(0xFF38BDF8),
    hydrationContainer: Color(0xFF00344D),
    stepsAccent: Color(0xFF34D399),
    stepsContainer: Color(0xFF003824),
    coinGold: Color(0xFFF2C14E),
    freezeIce: Color(0xFF22D3EE),
    offlineAmber: Color(0xFFFA9129),
    dangerRed: Color(0xFFFF897D),
    flameTier1: Color(0xFFF2C14E),
    flameTier2: Color(0xFFF59E0B),
    flameTier3: Color(0xFFEC4899),
    flameTier4: Color(0xFFB5A5C6),
  );

  @override
  VeloPalette copyWith({
    Color? bgPrimary,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? brandContainer,
    Color? onBrandContainer,
    Color? dustyPurple,
    Color? dustyPurpleLight,
    Color? dustyPurpleSoft,
    Color? heroLavenderCard,
    Color? heroInk,
    Color? heroSubtext,
    Color? hydrationAccent,
    Color? hydrationContainer,
    Color? stepsAccent,
    Color? stepsContainer,
    Color? coinGold,
    Color? freezeIce,
    Color? offlineAmber,
    Color? dangerRed,
    Color? flameTier1,
    Color? flameTier2,
    Color? flameTier3,
    Color? flameTier4,
  }) {
    return VeloPalette(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      brandContainer: brandContainer ?? this.brandContainer,
      onBrandContainer: onBrandContainer ?? this.onBrandContainer,
      dustyPurple: dustyPurple ?? this.dustyPurple,
      dustyPurpleLight: dustyPurpleLight ?? this.dustyPurpleLight,
      dustyPurpleSoft: dustyPurpleSoft ?? this.dustyPurpleSoft,
      heroLavenderCard: heroLavenderCard ?? this.heroLavenderCard,
      heroInk: heroInk ?? this.heroInk,
      heroSubtext: heroSubtext ?? this.heroSubtext,
      hydrationAccent: hydrationAccent ?? this.hydrationAccent,
      hydrationContainer: hydrationContainer ?? this.hydrationContainer,
      stepsAccent: stepsAccent ?? this.stepsAccent,
      stepsContainer: stepsContainer ?? this.stepsContainer,
      coinGold: coinGold ?? this.coinGold,
      freezeIce: freezeIce ?? this.freezeIce,
      offlineAmber: offlineAmber ?? this.offlineAmber,
      dangerRed: dangerRed ?? this.dangerRed,
      flameTier1: flameTier1 ?? this.flameTier1,
      flameTier2: flameTier2 ?? this.flameTier2,
      flameTier3: flameTier3 ?? this.flameTier3,
      flameTier4: flameTier4 ?? this.flameTier4,
    );
  }

  @override
  VeloPalette lerp(ThemeExtension<VeloPalette>? other, double t) {
    if (other is! VeloPalette) return this;
    return VeloPalette(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      brandContainer: Color.lerp(brandContainer, other.brandContainer, t)!,
      onBrandContainer:
          Color.lerp(onBrandContainer, other.onBrandContainer, t)!,
      dustyPurple: Color.lerp(dustyPurple, other.dustyPurple, t)!,
      dustyPurpleLight:
          Color.lerp(dustyPurpleLight, other.dustyPurpleLight, t)!,
      dustyPurpleSoft: Color.lerp(dustyPurpleSoft, other.dustyPurpleSoft, t)!,
      heroLavenderCard:
          Color.lerp(heroLavenderCard, other.heroLavenderCard, t)!,
      heroInk: Color.lerp(heroInk, other.heroInk, t)!,
      heroSubtext: Color.lerp(heroSubtext, other.heroSubtext, t)!,
      hydrationAccent: Color.lerp(hydrationAccent, other.hydrationAccent, t)!,
      hydrationContainer:
          Color.lerp(hydrationContainer, other.hydrationContainer, t)!,
      stepsAccent: Color.lerp(stepsAccent, other.stepsAccent, t)!,
      stepsContainer: Color.lerp(stepsContainer, other.stepsContainer, t)!,
      coinGold: Color.lerp(coinGold, other.coinGold, t)!,
      freezeIce: Color.lerp(freezeIce, other.freezeIce, t)!,
      offlineAmber: Color.lerp(offlineAmber, other.offlineAmber, t)!,
      dangerRed: Color.lerp(dangerRed, other.dangerRed, t)!,
      flameTier1: Color.lerp(flameTier1, other.flameTier1, t)!,
      flameTier2: Color.lerp(flameTier2, other.flameTier2, t)!,
      flameTier3: Color.lerp(flameTier3, other.flameTier3, t)!,
      flameTier4: Color.lerp(flameTier4, other.flameTier4, t)!,
    );
  }
}

extension VeloPaletteContext on BuildContext {
  VeloPalette get veloColors =>
      Theme.of(this).extension<VeloPalette>() ?? VeloPalette.dark;
}
