import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography setup matching Stitch AI's Plus Jakarta Sans & Source Code Pro metric scale.
class VeloTypography {
  const VeloTypography._();

  static TextTheme buildTextTheme(
    Color primary,
    Color secondary, {
    bool useGoogleFonts = true,
  }) {
    TextStyle style({
      required double fontSize,
      required FontWeight fontWeight,
      double? letterSpacing,
      double? height,
      required Color color,
      List<FontFeature>? fontFeatures,
    }) {
      if (useGoogleFonts) {
        return GoogleFonts.plusJakartaSans(
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
          color: color,
          fontFeatures: fontFeatures,
        );
      }
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
        fontFeatures: fontFeatures,
      );
    }

    return TextTheme(
      displayLarge: style(
        fontSize: 40,
        height: 44 / 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.75,
        color: primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      displaySmall: style(
        fontSize: 32,
        height: 36 / 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primary,
      ),
      headlineMedium: style(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: primary,
      ),
      headlineSmall: style(
        fontSize: 20,
        height: 26 / 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primary,
      ),
      titleLarge: style(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: style(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: style(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: primary,
      ),
      bodyMedium: style(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      bodySmall: style(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      labelLarge: style(
        fontSize: 14,
        height: 18 / 14,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      labelMedium: style(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w700,
        color: secondary,
      ),
    );
  }

  static TextStyle tabularMetric(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
