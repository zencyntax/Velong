import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/utils/format.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../hydration/presentation/hydration_controller.dart';
import '../../map_explorer/domain/fog_grid_service.dart';
import '../../map_explorer/domain/mystery_route_service.dart';
import '../domain/sport_type.dart';
import '../domain/sweat_loss_calculator.dart';
import '../domain/track_math.dart';

class CompletedWorkoutSummary {
  const CompletedWorkoutSummary({
    required this.workoutId,
    required this.sport,
    required this.durationSec,
    required this.distanceMeters,
    required this.avgPaceSecPerKm,
    required this.calories,
    required this.sweatLossMl,
    required this.routePoints,
    required this.checkpointsClaimed,
    required this.isMysteryRoute,
    required this.syncedOnline,
  });

  final String? workoutId;
  final SportType sport;
  final int durationSec;
  final double distanceMeters;
  final double? avgPaceSecPerKm;
  final int calories;
  final int sweatLossMl;
  final List<LatLng> routePoints;
  final int checkpointsClaimed;
  final bool isMysteryRoute;
  final bool syncedOnline;
}

class TrackerState {
  const TrackerState({
    this.sport = SportType.run,
    this.isRecording = false,
    this.isPaused = false,
    this.elapsedSec = 0,
    this.distanceMeters = 0,
    this.elevationGainM = 0,
    this.points = const [],
    this.currentPosition,
    this.activeMysteryRoute,
    this.claimedCheckpoints = const {},
    this.lastHydrationPingMin = 0,
    this.statusMessage,
  });

  final SportType sport;
  final bool isRecording;
  final bool isPaused;
  final int elapsedSec;
  final double distanceMeters;
  final double elevationGainM;
  final List<LatLng> points;
  final LatLng? currentPosition;
  final MysteryRoute? activeMysteryRoute;
  final Set<int> claimedCheckpoints;
  final int lastHydrationPingMin;
  final String? statusMessage;

  double? get avgPaceSecKm => paceSecPerKm(distanceM: distanceMeters, movingSec: elapsedSec);

  TrackerState copyWith({
    SportType? sport,
    bool? isRecording,
    bool? isPaused,
    int? elapsedSec,
    double? distanceMeters,
    double? elevationGainM,
    List<LatLng>? points,
    LatLng? currentPosition,
    MysteryRoute? activeMysteryRoute,
    bool clearMysteryRoute = false,
    Set<int>? claimedCheckpoints,
    int? lastHydrationPingMin,
    String? statusMessage,
  }) =>
      TrackerState(
        sport: sport ?? this.sport,
        isRecording: isRecording ?? this.isRecording,
        isPaused: isPaused ?? this.isPaused,
        elapsedSec: elapsedSec ?? this.elapsedSec,
        distanceMeters: distanceMeters ?? this.distanceMeters,
        elevationGainM: elevationGainM ?? this.elevationGainM,
        points: points ?? this.points,
        currentPosition: currentPosition ?? this.currentPosition,
        activeMysteryRoute:
            clearMysteryRoute ? null : (activeMysteryRoute ?? this.activeMysteryRoute),
        claimedCheckpoints: claimedCheckpoints ?? this.claimedCheckpoints,
        lastHydrationPingMin: lastHydrationPingMin ?? this.lastHydrationPingMin,
        statusMessage: statusMessage,
      );
}

class WorkoutTrackerNotifier extends Notifier<TrackerState> {
  Timer? _timer;
  StreamSubscription<Position>? _gpsSub;
  TrackAccumulator? _acc;
  DateTime? _startedAt;
  String? _sessionId;

  @override
  TrackerState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _gpsSub?.cancel();
    });
    return const TrackerState();
  }

  void setSport(SportType sport) {
    if (state.isRecording) return;
    state = state.copyWith(sport: sport);
  }

  void attachMysteryRoute(MysteryRoute route) {
    state = state.copyWith(
      activeMysteryRoute: route,
      claimedCheckpoints: const {},
      statusMessage: 'Rute Misteri siap! Ikuti pin untuk klaim Mystery Chest.',
    );
  }

  void clearMysteryRoute() {
    state = state.copyWith(clearMysteryRoute: true, claimedCheckpoints: const {});
  }

  Future<void> locateOnce() async {
    try {
      final perm = await _ensurePermission();
      if (!perm) return;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      state = state.copyWith(currentPosition: LatLng(pos.latitude, pos.longitude));
    } catch (_) {
      // Fallback Jakarta center if emulator has no fix yet.
      state = state.copyWith(currentPosition: const LatLng(-6.200000, 106.816666));
    }
  }

  Future<bool> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      state = state.copyWith(statusMessage: 'Aktifkan layanan lokasi (GPS) di perangkat.');
      return false;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
      state = state.copyWith(statusMessage: 'Izin lokasi diperlukan untuk merekam rute GPS.');
      return false;
    }
    return true;
  }

  Future<void> startWorkout() async {
    if (state.isRecording) return;
    final ok = await _ensurePermission();
    if (!ok) return;

    _acc = TrackAccumulator(sport: state.sport);
    _startedAt = DateTime.now();
    _sessionId = 'sess_${_startedAt!.millisecondsSinceEpoch}';

    state = state.copyWith(
      isRecording: true,
      isPaused: false,
      elapsedSec: 0,
      distanceMeters: 0,
      elevationGainM: 0,
      points: const [],
      claimedCheckpoints: const {},
      lastHydrationPingMin: 0,
      statusMessage: null,
    );

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isRecording || state.isPaused) return;
      final nextSec = state.elapsedSec + 1;
      final activeMinutes = nextSec ~/ 60;
      var pingMin = state.lastHydrationPingMin;
      if (activeMinutes >= 30 && activeMinutes - pingMin >= 30) {
        pingMin = activeMinutes;
        NotificationService.instance.showHydrationPing(minutesActive: activeMinutes);
      }
      state = state.copyWith(elapsedSec: nextSec, lastHydrationPingMin: pingMin);
    });

    _gpsSub?.cancel();
    _gpsSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 4,
      ),
    ).listen(_onPosition);
  }

  void _onPosition(Position pos) {
    if (!state.isRecording || state.isPaused || _acc == null) return;
    final pt = TrackPoint(
      lat: pos.latitude,
      lng: pos.longitude,
      time: DateTime.now(),
      altitude: pos.altitude,
      accuracy: pos.accuracy,
      speed: pos.speed,
    );
    final kept = _acc!.add(pt);
    final current = LatLng(pos.latitude, pos.longitude);
    if (kept && _sessionId != null) {
      ref.read(appDatabaseProvider).appendTrackPoint(
            sessionId: _sessionId!,
            lat: pt.lat,
            lng: pt.lng,
            altitude: pt.altitude,
            accuracy: pt.accuracy,
            recordedAt: pt.time,
          );
    }

    // Check Mystery Checkpoint proximity (<= 35m)
    var claimed = state.claimedCheckpoints;
    String? msg = state.statusMessage;
    final mystery = state.activeMysteryRoute;
    if (mystery != null) {
      for (final cp in mystery.checkpoints) {
        if (claimed.contains(cp.index)) continue;
        final d = haversineMeters(
          current.latitude,
          current.longitude,
          cp.point.latitude,
          cp.point.longitude,
        );
        if (d <= 35.0) {
          claimed = {...claimed, cp.index};
          msg = 'Mystery Checkpoint #${cp.index} terbuka! (+${cp.rewardXp} XP)';
        }
      }
    }

    state = state.copyWith(
      currentPosition: current,
      distanceMeters: _acc!.distanceM,
      elevationGainM: _acc!.elevationGainM,
      points: _acc!.accepted.map((p) => LatLng(p.lat, p.lng)).toList(),
      claimedCheckpoints: claimed,
      statusMessage: msg,
    );
  }

  void togglePause() {
    if (!state.isRecording) return;
    state = state.copyWith(isPaused: !state.isPaused);
  }

  Future<CompletedWorkoutSummary> finishWorkout() async {
    _timer?.cancel();
    await _gpsSub?.cancel();
    _gpsSub = null;

    final endedAt = DateTime.now();
    final startedAt = _startedAt ?? endedAt.subtract(Duration(seconds: state.elapsedSec));
    final profile = ref.read(profileProvider).value;
    final weightKg = profile?.weightKg ?? 65.0;

    final accepted = _acc?.accepted ?? const <TrackPoint>[];
    final distanceM = state.distanceMeters;
    final durationSec = state.elapsedSec;
    final pace = paceSecPerKm(distanceM: distanceM, movingSec: durationSec);
    final calories = estimateCalories(
      sport: state.sport,
      distanceM: distanceM,
      movingSec: durationSec,
      weightKg: weightKg,
    );
    final sweatMl = calculateSweatLossMl(
      type: state.sport,
      durationSec: durationSec,
      distanceMeters: distanceM,
      weightKg: weightKg,
    );
    final cellIds = cellsForTrack(accepted).toList();
    final checkpointsClaimed = state.claimedCheckpoints.length;
    final isMystery = state.activeMysteryRoute != null;

    final rpcParams = {
      'p_day': VeloFormat.dayKey(endedAt),
      'p_activity_type': state.sport.code,
      'p_started_at': startedAt.toUtc().toIso8601String(),
      'p_ended_at': endedAt.toUtc().toIso8601String(),
      'p_duration_sec': durationSec,
      'p_distance_m': distanceM,
      'p_avg_pace_sec_km': pace,
      'p_elevation_gain_m': state.elevationGainM,
      'p_calories': calories,
      'p_sweat_loss_ml': sweatMl,
      'p_route_geojson': accepted.map((e) => e.toJson()).toList(),
      'p_is_mystery_route': isMystery,
      'p_checkpoints_claimed': checkpointsClaimed,
      'p_cell_ids': cellIds,
    };

    String? workoutId;
    var synced = false;
    try {
      final res = await ref
          .read(supabaseClientProvider)
          .rpc('record_workout_and_sync_state', params: rpcParams);
      workoutId = res?.toString();
      synced = true;
    } catch (_) {
      await ref.read(syncServiceProvider).queueWorkout(rpcParams);
    }

    if (_sessionId != null) {
      await ref.read(appDatabaseProvider).clearSessionPoints(_sessionId!);
    }

    final pts = [...state.points];
    state = TrackerState(
      sport: state.sport,
      currentPosition: state.currentPosition,
    );

    _refInvalidateAfterWorkout();

    return CompletedWorkoutSummary(
      workoutId: workoutId,
      sport: state.sport,
      durationSec: durationSec,
      distanceMeters: distanceM,
      avgPaceSecPerKm: pace,
      calories: calories,
      sweatLossMl: sweatMl,
      routePoints: pts,
      checkpointsClaimed: checkpointsClaimed,
      isMysteryRoute: isMystery,
      syncedOnline: synced,
    );
  }

  void _refInvalidateAfterWorkout() {
    ref.invalidate(dailySummaryProvider);
    ref.invalidate(profileProvider);
  }
}

final workoutTrackerProvider =
    NotifierProvider<WorkoutTrackerNotifier, TrackerState>(WorkoutTrackerNotifier.new);
