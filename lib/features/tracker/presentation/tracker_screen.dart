import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hydrapet/presentation/hydrapet_card.dart';
import '../../map_explorer/domain/fog_grid_service.dart';
import '../../map_explorer/domain/mystery_route_service.dart';
import '../../map_explorer/presentation/explored_cells_provider.dart';
import '../../social/presentation/publish_workout_sheet.dart';
import '../../story_card/presentation/story_card_sheet.dart';
import '../domain/sport_type.dart';
import 'workout_tracker_controller.dart';

class TrackerScreen extends ConsumerStatefulWidget {
  const TrackerScreen({super.key});

  @override
  ConsumerState<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends ConsumerState<TrackerScreen> {
  final _mapController = MapController();
  double _mysteryDistanceKm = 3.0;
  bool _spinning = false;
  int _spinSeed = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(workoutTrackerProvider.notifier).locateOnce());
  }

  Future<void> _spinMysteryRoute() async {
    setState(() {
      _spinning = true;
      _spinSeed++;
    });
    try {
      final tracker = ref.read(workoutTrackerProvider);
      final center = tracker.currentPosition ?? const LatLng(-6.200000, 106.816666);
      final explored = ref.read(exploredCellsProvider).value ?? const <String>{};
      final service = MysteryRouteService(orsApiKey: Env.orsApiKey);
      final route = await service.generate(
        startLat: center.latitude,
        startLng: center.longitude,
        targetDistanceM: _mysteryDistanceKm * 1000,
        sport: tracker.sport,
        exploredCells: explored,
        seed: _spinSeed,
      );
      ref.read(workoutTrackerProvider.notifier).attachMysteryRoute(route);
      if (route.polyline.isNotEmpty) {
        _mapController.move(route.polyline.first, 14.5);
      }
    } finally {
      if (mounted) setState(() => _spinning = false);
    }
  }

  Future<void> _finishWorkout() async {
    final summary = await ref.read(workoutTrackerProvider.notifier).finishWorkout();
    ref.invalidate(exploredCellsProvider);
    if (!mounted) return;
    await _showPostWorkoutDialog(summary);
  }

  Future<void> _showPostWorkoutDialog(CompletedWorkoutSummary summary) async {
    final profile = ref.read(profileProvider).value;
    final pet = ref.read(hydraPetProvider).value;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(VeloSpace.l, VeloSpace.s, VeloSpace.l, VeloSpace.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Latihan Selesai!', style: VeloText.headingSm),
            const SizedBox(height: VeloSpace.s),
            Text(
              summary.syncedOnline
                  ? 'Sweat Debt bertambah +${summary.sweatLossMl} ml ke target minum hari ini.'
                  : 'Tersimpan offline. Akan otomatis sinkron saat terhubung internet.',
              style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
            ),
            const SizedBox(height: VeloSpace.m),
            VeloCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MetricBlock(
                    value: VeloFormat.km(summary.distanceMeters),
                    unit: 'km',
                    label: 'Jarak',
                  ),
                  MetricBlock(
                    value: VeloFormat.duration(summary.durationSec),
                    label: 'Durasi',
                  ),
                  MetricBlock(
                    value: '+${summary.sweatLossMl}',
                    unit: 'ml',
                    label: 'Keringat',
                  ),
                ],
              ),
            ),
            const SizedBox(height: VeloSpace.l),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => PublishWorkoutSheet(summary: summary),
                );
              },
              icon: const Icon(Icons.public_rounded),
              label: const Text('Posting ke Feed Publik / Teman'),
            ),
            const SizedBox(height: VeloSpace.s),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => StoryCardSheet(
                    summary: summary,
                    streakDays: profile?.currentStreak ?? 1,
                    petName: pet?.petName ?? 'Tirta',
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome_mosaic_outlined),
              label: const Text('Buat Story Card (PNG)'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(workoutTrackerProvider);
    final explored = ref.watch(exploredCellsProvider).value ?? const <String>{};
    final center = s.currentPosition ?? const LatLng(-6.200000, 106.816666);

    final exploredPolygons = <Polygon>[
      for (final id in explored.take(250))
        () {
          final c = FogCell.parse(id);
          return Polygon(
            points: [
              LatLng(c.south, c.west),
              LatLng(c.north, c.west),
              LatLng(c.north, c.east),
              LatLng(c.south, c.east),
            ],
            color: VeloColors.verdantGreen.withValues(alpha: 0.22),
            borderColor: VeloColors.verdantGreen.withValues(alpha: 0.45),
            borderStrokeWidth: 1,
          );
        }(),
    ];

    final explorePct = (explorationShare(
              centerLat: center.latitude,
              centerLng: center.longitude,
              radiusM: 1000,
              explored: explored,
            ) *
            100)
        .toStringAsFixed(1);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(initialCenter: center, initialZoom: 15),
                    children: [
                      TileLayer(
                        urlTemplate: Env.osmTileUrl,
                        userAgentPackageName: Env.userAgentPackage,
                      ),
                      if (exploredPolygons.isNotEmpty) PolygonLayer(polygons: exploredPolygons),
                      if (s.activeMysteryRoute != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: s.activeMysteryRoute!.polyline,
                              color: VeloColors.iris,
                              strokeWidth: 5,
                            ),
                          ],
                        ),
                      if (s.points.length >= 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: s.points,
                              color: VeloColors.emberOrange,
                              strokeWidth: 6,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: center,
                            width: 24,
                            height: 24,
                            child: Container(
                              decoration: BoxDecoration(
                                color: VeloColors.emberOrange,
                                shape: BoxShape.circle,
                                border: Border.all(color: VeloColors.paperWhite, width: 3),
                              ),
                            ),
                          ),
                          if (s.activeMysteryRoute != null)
                            for (final cp in s.activeMysteryRoute!.checkpoints)
                              Marker(
                                point: cp.point,
                                width: 36,
                                height: 36,
                                child: Icon(
                                  s.claimedCheckpoints.contains(cp.index)
                                      ? Icons.check_circle_rounded
                                      : Icons.card_giftcard_rounded,
                                  color: s.claimedCheckpoints.contains(cp.index)
                                      ? VeloColors.verdantGreen
                                      : VeloColors.iris,
                                  size: 30,
                                ),
                              ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    top: VeloSpace.m,
                    left: VeloSpace.m,
                    right: VeloSpace.m,
                    child: Wrap(
                      spacing: VeloSpace.s,
                      runSpacing: VeloSpace.s,
                      children: [
                        VeloTag(
                          label: 'Area Terbuka $explorePct%',
                          icon: Icons.explore_outlined,
                          background: VeloColors.paperWhite,
                        ),
                        if (s.activeMysteryRoute != null)
                          VeloTag(
                            label:
                                'Mystery ${s.claimedCheckpoints.length}/${s.activeMysteryRoute!.checkpoints.length}',
                            icon: Icons.casino_outlined,
                            background: VeloColors.iris,
                            foreground: VeloColors.paperWhite,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(VeloSpace.l),
              color: VeloColors.paperWhite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (s.statusMessage != null) ...[
                    Text(
                      s.statusMessage!,
                      style: VeloText.caption.copyWith(color: VeloColors.iris),
                    ),
                    const SizedBox(height: VeloSpace.s),
                  ],
                  if (!s.isRecording) ...[
                    Wrap(
                      spacing: VeloSpace.s,
                      children: [
                        for (final sp in SportType.values)
                          ChoiceChip(
                            label: Text(sp.label),
                            selected: s.sport == sp,
                            onSelected: (_) =>
                                ref.read(workoutTrackerProvider.notifier).setSport(sp),
                          ),
                      ],
                    ),
                    const SizedBox(height: VeloSpace.m),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _spinning ? null : _spinMysteryRoute,
                            icon: const Icon(Icons.explore_rounded),
                            label: Text(_spinning
                                ? 'Membuat...'
                                : 'Spin Mystery (${_mysteryDistanceKm.toInt()} km)'),
                          ),
                        ),
                        const SizedBox(width: VeloSpace.s),
                        DropdownButton<double>(
                          value: _mysteryDistanceKm,
                          underline: const SizedBox.shrink(),
                          items: const [
                            DropdownMenuItem(value: 2.0, child: Text('2 km')),
                            DropdownMenuItem(value: 3.0, child: Text('3 km')),
                            DropdownMenuItem(value: 5.0, child: Text('5 km')),
                            DropdownMenuItem(value: 10.0, child: Text('10 km')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _mysteryDistanceKm = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: VeloSpace.m),
                    FilledButton.icon(
                      onPressed: () =>
                          ref.read(workoutTrackerProvider.notifier).startWorkout(),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text('Mulai ${s.sport.label}'),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MetricBlock(
                          value: VeloFormat.km(s.distanceMeters),
                          unit: 'km',
                          label: 'Jarak',
                        ),
                        MetricBlock(
                          value: VeloFormat.duration(s.elapsedSec),
                          label: 'Waktu',
                        ),
                        MetricBlock(
                          value: VeloFormat.pace(s.avgPaceSecKm),
                          unit: '/km',
                          label: 'Pace',
                        ),
                      ],
                    ),
                    const SizedBox(height: VeloSpace.m),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                ref.read(workoutTrackerProvider.notifier).togglePause(),
                            child: Text(s.isPaused ? 'Lanjut' : 'Jeda'),
                          ),
                        ),
                        const SizedBox(width: VeloSpace.m),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: VeloColors.signalRedOrange,
                            ),
                            onPressed: _finishWorkout,
                            child: const Text('Selesai'),
                          ),
                        ),
                      ],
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
