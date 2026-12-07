import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../../../data/models/activity_session_model.dart';
import '../providers/tracking_provider.dart';

/// Matches Stitch AI `code (7).html`: Top interactive map + anchored control sheet.
class ActivityPrepScreen extends ConsumerWidget {
  const ActivityPrepScreen({
    super.key,
    this.showMapTiles = true,
  });

  final bool showMapTiles;

  String _metricHint(SportType sport) {
    switch (sport) {
      case SportType.run:
        return 'Metrik utama: Pace (menit/km), Jarak, & Kalori';
      case SportType.bike:
        return 'Metrik utama: Kecepatan (km/j), Jarak, & Kalori';
      case SportType.walk:
        return 'Metrik utama: Pace (menit/km), Langkah, & Jarak';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.veloColors;
    final tracking = ref.watch(trackingProvider);
    final isOnline = ref.watch(connectivityProvider);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                VeloRouteMap(
                  points: const [],
                  borderRadius: 0,
                  showTiles: showMapTiles && isOnline,
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceCard,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: palette.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: palette.stepsAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'GPS Siap · Akurasi 4m',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: palette.textPrimary),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: palette.surfaceCard,
                            shape: BoxShape.circle,
                            border: Border.all(color: palette.borderSubtle),
                          ),
                          child: Icon(
                            Icons.my_location_rounded,
                            size: 20,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isOnline)
                  const Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: OfflineBanner(
                      message: 'Offline: Rute tetap direkam & disimpan lokal.',
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 94),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border(
                top: BorderSide(color: palette.borderSubtle),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pilih Jenis Olahraga',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  _metricHint(tracking.selectedSport),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: SportType.values.map((sport) {
                    final selected = tracking.selectedSport == sport;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: sport == SportType.values.last ? 0 : 8,
                        ),
                        child: InkWell(
                          onTap: () => ref
                              .read(trackingProvider.notifier)
                              .selectSport(sport),
                          borderRadius: BorderRadius.circular(20),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? palette.brandContainer
                                  : palette.surfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? palette.brandPrimary
                                    : palette.borderSubtle,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  sport.icon,
                                  size: 24,
                                  color: selected
                                      ? palette.onBrandContainer
                                      : palette.textSecondary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  sport.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: selected
                                            ? palette.onBrandContainer
                                            : palette.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(trackingProvider.notifier).startSession();
                    context.push(RoutePaths.liveTracking);
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 22),
                  label: Text('Mulai ${tracking.selectedSport.label}'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
