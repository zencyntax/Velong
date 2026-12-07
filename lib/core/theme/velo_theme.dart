import 'package:flutter/material.dart';

import 'velo_colors.dart';
import 'velo_typography.dart';

/// Builds adaptive Material 3 Light and Dark themes aligned with Stitch AI tokens.
class VeloTheme {
  const VeloTheme._();

  static ThemeData light({bool useGoogleFonts = true}) =>
      _buildTheme(Brightness.light, VeloPalette.light, useGoogleFonts);

  static ThemeData dark({bool useGoogleFonts = true}) =>
      _buildTheme(Brightness.dark, VeloPalette.dark, useGoogleFonts);

  static ThemeData _buildTheme(
    Brightness brightness,
    VeloPalette palette,
    bool useGoogleFonts,
  ) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.brandPrimary,
      onPrimary: palette.onBrandPrimary,
      primaryContainer: palette.brandContainer,
      onPrimaryContainer: palette.onBrandContainer,
      secondary: palette.hydrationAccent,
      onSecondary: Colors.white,
      secondaryContainer: palette.hydrationContainer,
      onSecondaryContainer: palette.hydrationAccent,
      tertiary: palette.stepsAccent,
      onTertiary: Colors.white,
      error: palette.dangerRed,
      onError: Colors.white,
      surface: palette.surfaceCard,
      onSurface: palette.textPrimary,
      surfaceContainerHighest: palette.surfaceElevated,
      outline: palette.borderSubtle,
    );

    final textTheme = VeloTypography.buildTextTheme(
      palette.textPrimary,
      palette.textSecondary,
      useGoogleFonts: useGoogleFonts,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bgPrimary,
      textTheme: textTheme,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.bgPrimary,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: palette.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceCard,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: palette.textSecondary.withValues(alpha: 0.75),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.brandPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.dangerRed, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.brandPrimary,
          foregroundColor: palette.onBrandPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: palette.surfaceCard,
          foregroundColor: palette.textPrimary,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: palette.borderSubtle, width: 1),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surfaceCard,
        indicatorColor: palette.brandContainer,
        elevation: isDark ? 0 : 2,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? palette.brandPrimary : palette.textSecondary,
            fontWeight: FontWeight.w700,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.brandPrimary : palette.textSecondary,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
