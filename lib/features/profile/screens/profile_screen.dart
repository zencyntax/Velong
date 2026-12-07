import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../data/models/activity_session_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../providers/activity_history_provider.dart';

/// Matches Stitch AI `code (11).html`: Identity header, 3-col gamification stats,
/// offline sync queue banner, history with filter chips, theme toggle & logout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final historyState = ref.watch(activityHistoryProvider);
    final isOnline = ref.watch(connectivityProvider);
    final themeMode = ref.watch(themeModeProvider);
    final numFmt = NumberFormat.decimalPattern('id');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 108),
          children: [
            // Identity Header
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: palette.brandPrimary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.initials,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: palette.onBrandPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.brandContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    user.flameTier.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: palette.onBrandContainer,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // 3-Column Gamification Stats Grid
            Row(
              children: [
                Expanded(
                  child: _GamificationStatCard(
                    icon: Icons.local_fire_department_rounded,
                    iconColor: palette.flameTier2,
                    value: '${user.streakDays} Hari',
                    label: 'Streak',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _GamificationStatCard(
                    icon: Icons.monetization_on_rounded,
                    iconColor: palette.coinGold,
                    value: numFmt.format(user.coins),
                    label: 'Koin',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _GamificationStatCard(
                    icon: Icons.ac_unit_rounded,
                    iconColor: palette.freezeIce,
                    value: '${user.streakFreezeCount}',
                    label: 'Freeze',
                  ),
                ),
              ],
            ),
            // Offline Sync Queue Banner
            if (historyState.pendingSyncCount > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.offlineAmber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.offlineAmber),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_upload_rounded,
                      color: palette.offlineAmber,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${historyState.pendingSyncCount} Aktivitas Menunggu Sync',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: palette.offlineAmber),
                          ),
                          Text(
                            'Tersimpan aman di perangkat',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        if (!isOnline) {
                          ref
                              .read(connectivityProvider.notifier)
                              .setOnline(true);
                          return;
                        }
                        final count = await ref
                            .read(activityHistoryProvider.notifier)
                            .syncPendingNow();
                        if (context.mounted && count > 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('$count aktivitas berhasil disinkronkan.'),
                            ),
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: palette.dustyPurple,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isOnline ? 'Sinkronkan' : 'Online',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            // Riwayat Kegiatan + Ubah Target + Filter Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Riwayat Kegiatan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                GestureDetector(
                  onTap: () => context.push(RoutePaths.editGoals),
                  child: Text(
                    'Ubah Target',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: palette.brandPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipPill(
                    label: 'Semua',
                    selected: historyState.selectedFilter == null,
                    onTap: () => ref
                        .read(activityHistoryProvider.notifier)
                        .setFilter(null),
                  ),
                  ...SportType.values.map((sport) {
                    return _FilterChipPill(
                      label: sport.label,
                      selected: historyState.selectedFilter == sport,
                      onTap: () => ref
                          .read(activityHistoryProvider.notifier)
                          .setFilter(sport),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (historyState.filteredSessions.isEmpty)
              VeloCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Belum ada sesi pada kategori ini.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              )
            else
              ...historyState.filteredSessions.map((session) {
                final pending = session.syncStatus == SyncStatus.pendingSync;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VeloCard(
                    onTap: () => context.push(
                      '${RoutePaths.activityDetail}/${session.id}',
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.brandContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            session.sportType.icon,
                            color: palette.brandPrimary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${session.distanceKm.toStringAsFixed(2).replaceAll('.', ',')} km · ${session.formattedDuration}',
                                style: VeloTypography.tabularMetric(
                                  Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (pending)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  palette.offlineAmber.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Antrean',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: palette.offlineAmber),
                            ),
                          )
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: palette.textSecondary,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),
            // Pengaturan Tema & Keluar Card (code (11).html)
            VeloCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tema Tampilan',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      Row(
                        children: [
                          _ThemeChip(
                            label: 'Sistem',
                            selected: themeMode == ThemeMode.system,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                          const SizedBox(width: 4),
                          _ThemeChip(
                            label: 'Terang',
                            selected: themeMode == ThemeMode.light,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                          const SizedBox(width: 4),
                          _ThemeChip(
                            label: 'Gelap',
                            selected: themeMode == ThemeMode.dark,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Keluar dari Akun?'),
                          content: const Text(
                            'Sesi aktif di perangkat akan dihapus dan kamu akan diarahkan ke Welcome Screen.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.dangerRed,
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Keluar'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await ref.read(authProvider.notifier).logout();
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Keluar dari Akun',
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: palette.dangerRed),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // System Flows QA Simulation Card
            VeloCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Simulasi System Flows',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Koneksi Internet (Mode Online)'),
                    value: isOnline,
                    onChanged: (val) =>
                        ref.read(connectivityProvider.notifier).setOnline(val),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.local_fire_department_outlined,
                      color: palette.brandPrimary,
                    ),
                    title: const Text('Simulasikan Ganti Hari (Streak & Freeze)'),
                    onTap: () async {
                      final msg = await ref
                          .read(homeProvider.notifier)
                          .simulateDayRollover();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.timer_off_outlined,
                      color: palette.offlineAmber,
                    ),
                    title: const Text('Simulasikan Sesi Kedaluwarsa'),
                    onTap: () => ref.read(authProvider.notifier).expireSession(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GamificationStatCard extends StatelessWidget {
  const _GamificationStatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return VeloCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: VeloTypography.tabularMetric(
              Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? palette.brandPrimary : palette.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: selected ? null : Border.all(color: palette.borderSubtle),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected
                      ? palette.onBrandPrimary
                      : palette.textSecondary,
                ),
          ),
        ),
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.brandContainer : palette.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected
                    ? palette.onBrandContainer
                    : palette.textSecondary,
              ),
        ),
      ),
    );
  }
}
