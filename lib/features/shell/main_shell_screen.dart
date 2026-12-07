import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/connectivity_service.dart';
import '../../core/theme/velo_colors.dart';
import '../profile/providers/activity_history_provider.dart';

/// Floating pill 4-tab bottom navigation shell matching Stitch AI designs.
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
                'Koneksi kembali! $synced aktivitas offline berhasil disinkronkan.',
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
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: palette.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = currentIndex == index;
              final color =
                  selected ? palette.brandPrimary : palette.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == currentIndex,
                    );
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        size: 22,
                        color: color,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: color,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
