import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../../../data/models/activity_session_model.dart';
import '../../profile/providers/activity_history_provider.dart';

/// Matches Stitch AI `code (12).html`: Contextual header, map card, 2x2 Bento metrics, and notes.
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
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Aktivitas')),
        body: const Center(child: Text('Aktivitas tidak ditemukan.')),
      );
    }

    final isPending = session.syncStatus == SyncStatus.pendingSync;
    final dateText =
        DateFormat('EEE, d MMM · HH:mm').format(session.startedAt);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.surfaceCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.borderSubtle),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          dateText,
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
                      color: isPending
                          ? palette.offlineAmber.withValues(alpha: 0.16)
                          : palette.dustyPurpleSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isPending ? 'Antrean' : 'Tersinkron',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: isPending
                                ? palette.offlineAmber
                                : palette.heroLavenderCard,
                          ),
                    ),
                  ),
                ],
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
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: palette.borderSubtle),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: VeloRouteMap(
                      points: session.routePoints,
                      borderRadius: 28,
                      showTiles: showMapTiles,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.75,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _DetailBentoCard(
                        label: 'Jarak Total',
                        value:
                            '${session.distanceKm.toStringAsFixed(2).replaceAll('.', ',')} km',
                        icon: Icons.route_rounded,
                        iconColor: palette.coinGold,
                      ),
                      _DetailBentoCard(
                        label: 'Durasi',
                        value: session.formattedDuration,
                        icon: Icons.timer_outlined,
                        iconColor: palette.dustyPurpleLight,
                      ),
                      _DetailBentoCard(
                        label: session.sportType.prefersPaceMetric
                            ? 'Pace Rata-rata'
                            : 'Kecepatan',
                        value: session.formattedPaceOrSpeed,
                        icon: Icons.speed_rounded,
                        iconColor: palette.hydrationAccent,
                      ),
                      _DetailBentoCard(
                        label: 'Estimasi Kalori',
                        value: '${session.calories} kkal',
                        icon: Icons.local_fire_department_rounded,
                        iconColor: palette.coinGold,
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
