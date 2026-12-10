import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../providers/tracking_provider.dart';

class LiveTrackingScreen extends ConsumerWidget {
  const LiveTrackingScreen({
    super.key,
    this.showMapTiles = true,
  });

  final bool showMapTiles;

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final palette = context.veloColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Sesi Olahraga?'),
        content: const Text(
          'Data perekaman saat ini akan dihapus dan tidak disimpan ke riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjutkan Latihan'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: palette.dangerContainer,
              foregroundColor: palette.dangerText,
              side: BorderSide(color: palette.dangerText),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus Sesi'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(trackingProvider.notifier).cancelSession();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final state = ref.watch(trackingProvider);
    final isOnline = ref.watch(connectivityProvider);
    final isPaused = state.status == TrackingStatus.paused;

    final formattedPace = state.formattedPaceOrSpeed
        .replaceAll('/km', '')
        .replaceAll(' km/j', '');
    final paceUnit = state.selectedSport.prefersPaceMetric ? '/km' : 'km/j';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmCancel(context, ref);
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              flex: 4,
              child: Stack(
                children: [
                  VeloRouteMap(
                    points: state.routePoints,
                    borderRadius: 0,
                    showTiles: showMapTiles && isOnline,
                  ),
                  SafeArea(
                    bottom: false,
                    child: VeloResponsiveContainer(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: palette.surfaceCard,
                                borderRadius:
                                    BorderRadius.circular(VeloTheme.radius),
                                border: Border.all(color: palette.borderSubtle),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: isPaused
                                          ? palette.amberText
                                          : palette.stepsStroke,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '${isPaused ? 'Dijeda' : 'Merekam'} · ${state.selectedSport.label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(color: palette.textPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: palette.surfaceCard,
                              borderRadius:
                                  BorderRadius.circular(VeloTheme.radius),
                              border: Border.all(color: palette.borderSubtle),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.signal_cellular_alt_rounded,
                                  size: 16,
                                  color: palette.stepsText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'GPS Kuat',
                                  style:
                                      Theme.of(context).textTheme.labelMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: SafeArea(
                top: false,
                child: VeloResponsiveContainer(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: constraints.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(height: 4),
                            Column(
                              children: [
                                Text(
                                  'DURASI AKTIF',
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    state.formattedDuration,
                                    style:
                                        Theme.of(context).textTheme.displayLarge,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _LiveMetricCard(
                                        label: 'Jarak',
                                        value: state.distanceKm
                                            .toStringAsFixed(2)
                                            .replaceAll('.', ','),
                                        unit: 'km',
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _LiveMetricCard(
                                        label:
                                            state.selectedSport.prefersPaceMetric
                                                ? 'Pace'
                                                : 'Kecepatan',
                                        value: formattedPace,
                                        unit: paceUnit,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _LiveMetricCard(
                                        label: 'Kalori',
                                        value: '${state.calories}',
                                        unit: 'kkal',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (!isPaused)
                              FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  ref
                                      .read(trackingProvider.notifier)
                                      .pauseSession();
                                },
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                ),
                                icon: const Icon(Icons.pause_rounded, size: 24),
                                label: const Text('Jeda'),
                              )
                            else
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FilledButton.icon(
                                          onPressed: () {
                                            HapticFeedback.mediumImpact();
                                            ref
                                                .read(trackingProvider.notifier)
                                                .resumeSession();
                                          },
                                          style: FilledButton.styleFrom(
                                            minimumSize:
                                                const Size.fromHeight(54),
                                          ),
                                          icon: const Icon(
                                            Icons.play_arrow_rounded,
                                            size: 22,
                                          ),
                                          label: const Text('Lanjutkan'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: FilledButton.icon(
                                          onPressed: () {
                                            HapticFeedback.heavyImpact();
                                            final draft = ref
                                                .read(trackingProvider.notifier)
                                                .finishAndCreateDraft();
                                            context.pushReplacement(
                                              RoutePaths.workoutSummary,
                                              extra: draft,
                                            );
                                          },
                                          style: FilledButton.styleFrom(
                                            backgroundColor:
                                                palette.stepsContainer,
                                            foregroundColor: palette.stepsText,
                                            side: BorderSide(
                                              color: palette.stepsText,
                                            ),
                                            minimumSize:
                                                const Size.fromHeight(54),
                                          ),
                                          icon: const Icon(
                                            Icons.stop_rounded,
                                            size: 22,
                                          ),
                                          label: const Text('Selesai'),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () =>
                                        _confirmCancel(context, ref),
                                    style: TextButton.styleFrom(
                                      foregroundColor: palette.textSecondary,
                                      minimumSize: const Size(120, 44),
                                    ),
                                    child: const Text('Batalkan Sesi'),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveMetricCard extends StatelessWidget {
  const _LiveMetricCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return VeloCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: VeloTypography.tabularMetric(
                Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(unit, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
