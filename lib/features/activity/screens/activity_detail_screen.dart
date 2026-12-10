import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/stitch_top_bar.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../../../data/models/activity_session_model.dart';
import '../../profile/providers/activity_history_provider.dart';

class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({
    super.key,
    required this.activityId,
    this.showMapTiles = true,
  });

  final String activityId;
  final bool showMapTiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final session =
        ref.watch(activityHistoryProvider.notifier).findById(activityId);

    if (session == null) {
      return const Scaffold(
        body: SafeArea(
          child: VeloResponsiveContainer(
            child: Column(
              children: [
                StitchTopBar(title: 'Detail Aktivitas'),
                Expanded(
                  child: Center(
                    child: Text('Aktivitas tidak ditemukan.'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isPending = session.syncStatus == SyncStatus.pendingSync;
    final dateText = DateFormat('EEE, d MMM · HH:mm').format(session.startedAt);

    return Scaffold(
      body: SafeArea(
        child: VeloResponsiveContainer(
          child: Column(
            children: [
              StitchTopBar(
                title: session.title,
                subtitle: dateText,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? palette.amberContainer
                        : palette.stepsContainer,
                    borderRadius: BorderRadius.circular(VeloTheme.radius),
                  ),
                  child: Text(
                    isPending ? 'Antrean' : 'Tersinkron',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: isPending
                              ? palette.amberText
                              : palette.stepsText,
                        ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Container(
                      height: 208,
                      decoration: BoxDecoration(
                        color: palette.surfaceCard,
                        borderRadius: BorderRadius.circular(VeloTheme.radius),
                        border: Border.all(color: palette.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: VeloRouteMap(
                        points: session.routePoints,
                        borderRadius: VeloTheme.radius,
                        showTiles: showMapTiles,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailBentoCard(
                            label: 'Jarak Total',
                            value:
                                '${session.distanceKm.toStringAsFixed(2).replaceAll('.', ',')} km',
                            icon: Icons.route_rounded,
                            iconColor: palette.amberText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailBentoCard(
                            label: 'Durasi',
                            value: session.formattedDuration,
                            icon: Icons.timer_outlined,
                            iconColor: palette.irisAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailBentoCard(
                            label: session.sportType.prefersPaceMetric
                                ? 'Pace Rata-rata'
                                : 'Kecepatan',
                            value: session.formattedPaceOrSpeed,
                            icon: Icons.speed_rounded,
                            iconColor: palette.hydrationText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailBentoCard(
                            label: 'Estimasi Kalori',
                            value: '${session.calories} kkal',
                            icon: Icons.local_fire_department_rounded,
                            iconColor: palette.brandAccent,
                          ),
                        ),
                      ],
                    ),
                    if (session.notes.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      VeloCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catatan Aktivitas',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              session.notes,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _DetailBentoCard extends StatelessWidget {
  const _DetailBentoCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return VeloCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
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
              Icon(icon, size: 18, color: iconColor),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: VeloTypography.tabularMetric(
                Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
