import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/activity_session_model.dart';
import '../../auth/providers/auth_provider.dart';

enum TrackingStatus {
  idle,
  recording,
  paused,
}

class TrackingState {
  const TrackingState({
    this.selectedSport = SportType.run,
    this.status = TrackingStatus.idle,
    this.startedAt,
    this.elapsedSeconds = 0,
    this.distanceKm = 0.0,
    this.calories = 0,
    this.routePoints = const [],
    this.gpsSignalLabel = 'Sinyal GPS Kuat',
  });

  final SportType selectedSport;
  final TrackingStatus status;
  final DateTime? startedAt;
  final int elapsedSeconds;
  final double distanceKm;
  final int calories;
  final List<RoutePoint> routePoints;
  final String gpsSignalLabel;

  String get formattedDuration {
    final hours = elapsedSeconds ~/ 3600;
    final mins = (elapsedSeconds % 3600) ~/ 60;
    final secs = elapsedSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${mins.toString().padLeft(2, '0')}:'
          '${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  String get formattedPaceOrSpeed {
    if (elapsedSeconds <= 0 || distanceKm <= 0.01) {
      return selectedSport.prefersPaceMetric ? "--'--\"/km" : '0.0 km/j';
    }
    if (!selectedSport.prefersPaceMetric) {
      final speed = distanceKm / (elapsedSeconds / 3600.0);
      return '${speed.toStringAsFixed(1)} km/j';
    }
    final paceSec = (elapsedSeconds / distanceKm).round();
    final m = paceSec ~/ 60;
    final s = paceSec % 60;
    return "$m'${s.toString().padLeft(2, '0')}\"/km";
  }

  TrackingState copyWith({
    SportType? selectedSport,
    TrackingStatus? status,
    DateTime? startedAt,
    bool clearStartedAt = false,
    int? elapsedSeconds,
    double? distanceKm,
    int? calories,
    List<RoutePoint>? routePoints,
    String? gpsSignalLabel,
  }) {
    return TrackingState(
      selectedSport: selectedSport ?? this.selectedSport,
      status: status ?? this.status,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
      calories: calories ?? this.calories,
      routePoints: routePoints ?? this.routePoints,
      gpsSignalLabel: gpsSignalLabel ?? this.gpsSignalLabel,
    );
  }
}

class TrackingNotifier extends Notifier<TrackingState> {
  Timer? _timer;
  static const _startPoint = RoutePoint(latitude: -6.2146, longitude: 106.8205);

  @override
  TrackingState build() {
    ref.onDispose(() => _timer?.cancel());
    return const TrackingState();
  }

  void selectSport(SportType sport) {
    if (state.status != TrackingStatus.idle) return;
    state = state.copyWith(selectedSport: sport);
  }

  void startSession() {
    _timer?.cancel();
    state = TrackingState(
      selectedSport: state.selectedSport,
      status: TrackingStatus.recording,
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
      distanceKm: 0.02,
      calories: 2,
      routePoints: const [_startPoint],
    );
    _startTicker();
  }

  void pauseSession() {
    if (state.status != TrackingStatus.recording) return;
    _timer?.cancel();
    state = state.copyWith(status: TrackingStatus.paused);
  }

  void resumeSession() {
    if (state.status != TrackingStatus.paused) return;
    state = state.copyWith(status: TrackingStatus.recording);
    _startTicker();
  }

  void cancelSession() {
    _timer?.cancel();
    state = TrackingState(selectedSport: state.selectedSport);
  }

  ActivitySession finishAndCreateDraft() {
    _timer?.cancel();
    final user = ref.read(authProvider).user;
    final draft = ActivitySession(
      id: const Uuid().v4(),
      userId: user?.id ?? 'user-local',
      userName: user?.name ?? 'Atlet Velo',
      sportType: state.selectedSport,
      title: state.selectedSport.defaultTitle,
      startedAt: state.startedAt ?? DateTime.now(),
      durationSeconds: math.max(1, state.elapsedSeconds),
      distanceKm: double.parse(state.distanceKm.toStringAsFixed(2)),
      calories: math.max(1, state.calories),
      routePoints: state.routePoints.isEmpty
          ? const [_startPoint]
          : state.routePoints,
    );
    state = TrackingState(selectedSport: state.selectedSport);
    return draft;
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != TrackingStatus.recording) return;
      final nextSec = state.elapsedSeconds + 1;
      final kmPerSec = switch (state.selectedSport) {
        SportType.run => 0.0031, // ~11.1 km/h
        SportType.bike => 0.0062, // ~22.3 km/h
        SportType.walk => 0.0016, // ~5.8 km/h
      };
      final kcalPerSec = switch (state.selectedSport) {
        SportType.run => 0.21,
        SportType.bike => 0.18,
        SportType.walk => 0.09,
      };
      final nextDist = state.distanceKm + kmPerSec;
      final nextCalories = (nextSec * kcalPerSec).round();

      final angle = nextSec * 0.14;
      final last = state.routePoints.isNotEmpty
          ? state.routePoints.last
          : _startPoint;
      final deltaLat = math.cos(angle) * 0.00011;
      final deltaLng = math.sin(angle) * 0.00013 + 0.00004;
      final nextPoint = RoutePoint(
        latitude: last.latitude + deltaLat,
        longitude: last.longitude + deltaLng,
      );

      state = state.copyWith(
        elapsedSeconds: nextSec,
        distanceKm: nextDist,
        calories: nextCalories,
        routePoints: [...state.routePoints, nextPoint],
      );
    });
  }
}

final trackingProvider =
    NotifierProvider<TrackingNotifier, TrackingState>(TrackingNotifier.new);
