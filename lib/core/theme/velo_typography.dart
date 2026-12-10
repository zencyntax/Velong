import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale matching DESIGN.md (Nunito Sans substitute for Aquawax Pro,
/// falling back to system sans for micro <= 12px labels).
class VeloTypography {
  const VeloTypography._();

  static TextTheme buildTextTheme(
    Color primary,
    Color secondary, {
    bool useGoogleFonts = true,
  }) {
    TextStyle brandStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required Color color,
      List<FontFeature>? fontFeatures,
    }) {
      if (useGoogleFonts) {
        return GoogleFonts.nunitoSans(
          fontSize: fontSize,
          fontWeight: fontWeight,
          height: height,
          color: color,
          fontFeatures: fontFeatures,
        );
      }
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        color: color,
        fontFeatures: fontFeatures,
      );
    }

    TextStyle microStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required double height,
      required Color color,
    }) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        color: color,
      );
    }

    return TextTheme(
      displayLarge: brandStyle(
        fontSize: 40,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: primary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      displaySmall: brandStyle(
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      headlineMedium: brandStyle(
        fontSize: 22,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      headlineSmall: brandStyle(
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: brandStyle(
        fontSize: 18,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: brandStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      bodyLarge: brandStyle(
        fontSize: 16,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: primary,
      ),
      bodyMedium: brandStyle(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      bodySmall: microStyle(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
      labelLarge: brandStyle(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      labelMedium: microStyle(
        fontSize: 12,
        height: 1.2,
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
