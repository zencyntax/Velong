import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/velo_theme.dart';

class VeloApp extends ConsumerWidget {
  const VeloApp({
    super.key,
    this.showMapTiles = true,
    this.useGoogleFonts = true,
  });

  final bool showMapTiles;
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider(showMapTiles));
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Velo',
      debugShowCheckedModeBanner: false,
      theme: VeloTheme.light(useGoogleFonts: useGoogleFonts),
      darkTheme: VeloTheme.dark(useGoogleFonts: useGoogleFonts),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
