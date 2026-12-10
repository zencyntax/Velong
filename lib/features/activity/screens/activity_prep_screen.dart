import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../../../data/models/activity_session_model.dart';
import '../providers/tracking_provider.dart';

class ActivityPrepScreen extends ConsumerStatefulWidget {
  const ActivityPrepScreen({
    super.key,
    this.showMapTiles = true,
  });

  final bool showMapTiles;

  @override
  ConsumerState<ActivityPrepScreen> createState() => _ActivityPrepScreenState();
}

class _ActivityPrepScreenState extends ConsumerState<ActivityPrepScreen> {
  final MapController _mapController = MapController();
  bool _recentered = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  String _metricHint(SportType sport) {
    switch (sport) {
      case SportType.run:
        return 'Metrik utama: Pace (menit/km), Jarak, dan Kalori';
      case SportType.bike:
        return 'Metrik utama: Kecepatan (km/j), Jarak, dan Kalori';
      case SportType.walk:
        return 'Metrik utama: Pace (menit/km), Langkah, dan Jarak';
    }
  }

  void _recenterMap() {
    _mapController.move(VeloRouteMap.defaultCenter, 15.2);
    setState(() => _recentered = true);
  }

  @override
  Widget build(BuildContext context) {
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
                  showTiles: widget.showMapTiles && isOnline,
                  mapController: _mapController,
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
                              vertical: 10,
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
                                    color: palette.stepsStroke,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _recentered
                                        ? 'GPS Siap · Dipusatkan'
                                        : 'GPS Siap · Akurasi 4m',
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
                        Semantics(
                          button: true,
                          label: 'Pusatkan lokasi GPS',
                          child: Material(
                            color: palette.surfaceCard,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(VeloTheme.radius),
                              side: BorderSide(color: palette.borderSubtle),
                            ),
                            child: IconButton(
                              onPressed: _recenterMap,
                              tooltip: 'Pusatkan lokasi GPS',
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              icon: Icon(
                                Icons.my_location_rounded,
                                size: 20,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!isOnline)
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: VeloResponsiveContainer(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: OfflineBanner(
                        message:
                            'Offline: Rute tetap direkam dan disimpan lokal.',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(VeloTheme.radius),
              ),
              border: Border(
                top: BorderSide(color: palette.borderSubtle),
              ),
            ),
            child: VeloResponsiveContainer(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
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
                          child: Semantics(
                            button: true,
                            selected: selected,
                            label: 'Pilih olahraga ${sport.label}',
                            child: Material(
                              color: selected
                                  ? palette.brandAccentContainer
                                  : palette.surfaceElevated,
                              borderRadius:
                                  BorderRadius.circular(VeloTheme.radius),
                              child: InkWell(
                                onTap: () => ref
                                    .read(trackingProvider.notifier)
                                    .selectSport(sport),
                                borderRadius:
                                    BorderRadius.circular(VeloTheme.radius),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 72),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(VeloTheme.radius),
                                    border: Border.all(
                                      color: selected
                                          ? palette.brandAccent
                                          : palette.borderSubtle,
                                      width: selected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        sport.icon,
                                        size: 24,
                                        color: selected
                                            ? palette.brandAccent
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
                                                  ? palette.textPrimary
                                                  : palette.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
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
                      minimumSize: const Size.fromHeight(54),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    label: Text('Mulai ${tracking.selectedSport.label}'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
