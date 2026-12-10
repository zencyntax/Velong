import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/connectivity_service.dart';
import '../../core/theme/velo_colors.dart';
import '../../core/theme/velo_theme.dart';
import '../profile/providers/activity_history_provider.dart';

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    ref.watch(activityHistoryProvider);

    ref.listen<bool>(connectivityProvider, (previous, next) async {
      if (previous == false && next == true) {
        final synced =
            await ref.read(activityHistoryProvider.notifier).syncPendingNow();
        if (synced > 0 && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Koneksi kembali. $synced aktivitas offline berhasil disinkronkan.',
              ),
            ),
          );
        }
      }
    });

    final currentIndex = navigationShell.currentIndex;

    const items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Beranda',
      ),
      (
        icon: Icons.directions_run_outlined,
        activeIcon: Icons.directions_run_rounded,
        label: 'Aktivitas',
      ),
      (
        icon: Icons.groups_outlined,
        activeIcon: Icons.groups_rounded,
        label: 'Squad',
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil',
      ),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surfaceCard,
          border: Border(top: BorderSide(color: palette.borderSubtle)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final selected = currentIndex == index;
                final fgColor =
                    selected ? palette.brandAccent : palette.textSecondary;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: 'Menu ${item.label}',
                    child: InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        navigationShell.goBranch(
                          index,
                          initialLocation: index == currentIndex,
                        );
                      },
                      focusColor: palette.focusRing.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(VeloTheme.radius),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? palette.brandAccentContainer
                                    : Colors.transparent,
                                borderRadius:
                                    BorderRadius.circular(VeloTheme.radius),
                              ),
                              child: Icon(
                                selected ? item.activeIcon : item.icon,
                                size: 22,
                                color: selected
                                    ? palette.textPrimary
                                    : fgColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: selected
                                        ? palette.textPrimary
                                        : palette.textSecondary,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
