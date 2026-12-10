import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../data/models/activity_session_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../providers/activity_history_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final homeState = ref.watch(homeProvider);
    final historyState = ref.watch(activityHistoryProvider);
    final isOnline = ref.watch(connectivityProvider);
    final themeMode = ref.watch(themeModeProvider);
    final numFmt = NumberFormat.decimalPattern('id');
    final hydrationMl = homeState.habit.hydrationMl;
    final stepsCount = homeState.habit.stepsCount;
    final hydrationPct = user.hydrationGoalMl <= 0
        ? 0
        : ((hydrationMl / user.hydrationGoalMl).clamp(0.0, 1.0) * 100).round();
    final stepsPct = user.stepsGoal <= 0
        ? 0
        : ((stepsCount / user.stepsGoal).clamp(0.0, 1.0) * 100).round();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: VeloResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: palette.ctaBackground,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: palette.ctaForeground),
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
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: palette.brandAccentContainer,
                      borderRadius: BorderRadius.circular(VeloTheme.radius),
                      border: Border.all(
                        color: palette.brandAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      user.flameTier.label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: palette.textPrimary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _GamificationStatCard(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: user.flameTier.color(palette),
                      value: '${user.streakDays} Hari',
                      label: 'Streak',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _GamificationStatCard(
                      icon: Icons.monetization_on_rounded,
                      iconColor: palette.amberText,
                      value: numFmt.format(user.coins),
                      label: 'Koin',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _GamificationStatCard(
                      icon: Icons.ac_unit_rounded,
                      iconColor: palette.hydrationText,
                      value: '${user.streakFreezeCount}',
                      label: 'Freeze',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              VeloCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Target Harian Hari Ini',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push(RoutePaths.editGoals),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(88, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Ubah Target'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _DailyGoalSummaryTile(
                            label: 'Hidrasi',
                            percent: hydrationPct,
                            detail:
                                '${numFmt.format(hydrationMl)} / ${numFmt.format(user.hydrationGoalMl)} ml',
                            accentColor: palette.hydrationText,
                            trackColor: palette.hydrationContainer,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DailyGoalSummaryTile(
                            label: 'Langkah',
                            percent: stepsPct,
                            detail:
                                '${numFmt.format(stepsCount)} / ${numFmt.format(user.stepsGoal)}',
                            accentColor: palette.stepsText,
                            trackColor: palette.stepsContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (historyState.pendingSyncCount > 0) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.amberContainer,
                    borderRadius: BorderRadius.circular(VeloTheme.radius),
                    border: Border.all(color: palette.amberText),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_upload_rounded,
                        color: palette.amberText,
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
                                  ?.copyWith(color: palette.amberText),
                            ),
                            Text(
                              'Tersimpan aman di perangkat',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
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
                                content: Text(
                                  '$count aktivitas berhasil disinkronkan.',
                                ),
                              ),
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(88, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: Text(isOnline ? 'Sinkronkan' : 'Online'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Riwayat Kegiatan',
                style: Theme.of(context).textTheme.titleLarge,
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Belum ada sesi pada kategori ini.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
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
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: palette.brandAccentContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              session.sportType.icon,
                              color: palette.brandAccent,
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
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: palette.amberContainer,
                                borderRadius:
                                    BorderRadius.circular(VeloTheme.radius),
                              ),
                              child: Text(
                                'Antrean',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: palette.amberText),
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
              VeloCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tema Tampilan',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ThemeChip(
                            label: 'Sistem',
                            selected: themeMode == ThemeMode.system,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.system),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ThemeChip(
                            label: 'Terang',
                            selected: themeMode == ThemeMode.light,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ThemeChip(
                            label: 'Gelap',
                            selected: themeMode == ThemeMode.dark,
                            onTap: () => ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(ThemeMode.dark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () async {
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
                                  backgroundColor: palette.dangerContainer,
                                  foregroundColor: palette.dangerText,
                                  side: BorderSide(color: palette.dangerText),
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
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.dangerText,
                        backgroundColor: palette.dangerContainer,
                        side: BorderSide(color: palette.dangerText),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text('Keluar dari Akun'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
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
                        color: palette.brandAccent,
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
                        color: palette.amberText,
                      ),
                      title: const Text('Simulasikan Sesi Kedaluwarsa'),
                      onTap: () =>
                          ref.read(authProvider.notifier).expireSession(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyGoalSummaryTile extends StatelessWidget {
  const _DailyGoalSummaryTile({
    required this.label,
    required this.percent,
    required this.detail,
    required this.accentColor,
    required this.trackColor,
  });

  final String label;
  final int percent;
  final String detail;
  final Color accentColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(VeloTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$percent%',
                style: VeloTypography.tabularMetric(
                  Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: accentColor,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: VeloTypography.tabularMetric(
                Theme.of(context).textTheme.titleLarge,
              ),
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
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Filter riwayat $label',
        child: Material(
          color: selected ? palette.ctaBackground : palette.surfaceCard,
          borderRadius: BorderRadius.circular(VeloTheme.radius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(VeloTheme.radius),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(VeloTheme.radius),
                border: selected
                    ? null
                    : Border.all(color: palette.borderSubtle),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected
                          ? palette.ctaForeground
                          : palette.textSecondary,
                    ),
              ),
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
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema $label',
      child: Material(
        color: selected ? palette.ctaBackground : palette.surfaceElevated,
        borderRadius: BorderRadius.circular(VeloTheme.radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(VeloTheme.radius),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected
                        ? palette.ctaForeground
                        : palette.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
