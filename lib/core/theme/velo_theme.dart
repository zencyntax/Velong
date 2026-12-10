import 'package:flutter/material.dart';

import 'velo_colors.dart';

/// The single radius DESIGN.md prescribes for cards, buttons, tags and inputs.
abstract final class VeloRadius {
  static const double standard = 26;
  static const BorderRadius all = BorderRadius.all(Radius.circular(standard));
}

/// Spacing scale (8px base unit, DESIGN.md).
abstract final class VeloSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double element = 20;
  static const double l = 24;
  static const double card = 32;
  static const double xl = 40;
  static const double section = 48;
}

/// Type scale from DESIGN.md, adapted to a phone: the 60px display size is
/// reserved for live tracking numerals, where it earns its weight.
abstract final class VeloText {
  static const family = 'NunitoSans';

  static const display = TextStyle(
    fontFamily: family,
    fontSize: 60,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: VeloColors.graphite,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const heading = TextStyle(
    fontFamily: family,
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: VeloColors.graphite,
  );

  static const headingSm = TextStyle(
    fontFamily: family,
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: VeloColors.graphite,
  );

  static const subheading = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: VeloColors.graphite,
  );

  static const body = TextStyle(
    fontFamily: family,
    fontSize: 17,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: VeloColors.graphite,
  );

  static const bodySm = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: VeloColors.graphite,
  );

  static const label = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: VeloColors.graphite,
  );

  static const caption = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: VeloColors.graphiteSoft,
  );

  static const tiny = TextStyle(
    fontFamily: family,
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: VeloColors.graphiteSoft,
  );

  /// Big metric numerals inside cards.
  static const metric = TextStyle(
    fontFamily: family,
    fontSize: 30,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: VeloColors.graphite,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Label on Ember Orange buttons. 19px bold counts as large text, which is
  /// what lets white on Ember Orange (3.2:1) pass WCAG.
  static const buttonOnColor = TextStyle(
    fontFamily: family,
    fontSize: 19,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: VeloColors.paperWhite,
  );
}

ThemeData buildVeloTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: VeloColors.emberOrange,
    onPrimary: VeloColors.paperWhite,
    secondary: VeloColors.skyBlue,
    onSecondary: VeloColors.graphite,
    error: VeloColors.signalRedOrange,
    onError: VeloColors.paperWhite,
    surface: VeloColors.paperWhite,
    onSurface: VeloColors.graphite,
    surfaceContainerHighest: VeloColors.fog,
    outline: VeloColors.hairline,
  );

  final shape = RoundedRectangleBorder(borderRadius: VeloRadius.all);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: VeloText.family,
    scaffoldBackgroundColor: VeloColors.paperWhite,
    splashFactory: InkSparkle.splashFactory,
    textTheme: const TextTheme(
      displayLarge: VeloText.display,
      headlineMedium: VeloText.heading,
      headlineSmall: VeloText.headingSm,
      titleLarge: VeloText.subheading,
      titleMedium: VeloText.label,
      bodyLarge: VeloText.body,
      bodyMedium: VeloText.bodySm,
      labelLarge: VeloText.label,
      bodySmall: VeloText.caption,
      labelSmall: VeloText.tiny,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: VeloColors.paperWhite,
      foregroundColor: VeloColors.graphite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: VeloText.headingSm,
    ),
    // DESIGN.md: flat system, depth comes from color, never from shadow.
    cardTheme: CardThemeData(
      color: VeloColors.fog,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: shape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: VeloColors.emberOrange,
        foregroundColor: VeloColors.paperWhite,
        disabledBackgroundColor: VeloColors.hairline,
        disabledForegroundColor: VeloColors.graphiteSoft,
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: VeloText.buttonOnColor,
        shape: shape,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: VeloColors.graphite,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: VeloText.label,
        side: const BorderSide(color: VeloColors.graphite, width: 1.5),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: VeloColors.graphite,
        minimumSize: const Size(48, 48),
        textStyle: VeloText.label.copyWith(
          decoration: TextDecoration.underline,
        ),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: VeloColors.fog,
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      labelStyle: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
      floatingLabelStyle: VeloText.caption.copyWith(color: VeloColors.graphite),
      hintStyle: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
      border: OutlineInputBorder(
        borderRadius: VeloRadius.all,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: VeloRadius.all,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: VeloRadius.all,
        borderSide: const BorderSide(color: VeloColors.graphite, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: VeloRadius.all,
        borderSide: const BorderSide(color: VeloColors.signalRedOrange, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: VeloRadius.all,
        borderSide: const BorderSide(color: VeloColors.signalRedOrange, width: 2),
      ),
      errorStyle: VeloText.caption.copyWith(color: VeloColors.signalDeep),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: VeloColors.fog,
      selectedColor: VeloColors.graphite,
      labelStyle: VeloText.label,
      secondaryLabelStyle: VeloText.label.copyWith(color: VeloColors.paperWhite),
      side: BorderSide.none,
      shape: shape,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    dividerTheme: const DividerThemeData(
      color: VeloColors.hairline,
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: VeloColors.paperWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VeloRadius.standard)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: VeloColors.graphite,
      contentTextStyle: VeloText.bodySm.copyWith(color: VeloColors.paperWhite),
      behavior: SnackBarBehavior.floating,
      shape: shape,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: VeloColors.paperWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: shape,
      titleTextStyle: VeloText.headingSm,
      contentTextStyle: VeloText.body,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: VeloColors.graphite,
      linearTrackColor: VeloColors.hairline,
    ),
  );
}
