import 'package:flutter/material.dart';

enum SportType {
  run,
  bike,
  walk;

  String get label {
    switch (this) {
      case SportType.run:
        return 'Lari';
      case SportType.bike:
        return 'Sepeda';
      case SportType.walk:
        return 'Jalan';
    }
  }

  String get defaultTitle {
    switch (this) {
      case SportType.run:
        return 'Sesi Lari';
      case SportType.bike:
        return 'Sesi Bersepeda';
      case SportType.walk:
        return 'Sesi Jalan Santai';
    }
  }

  IconData get icon {
    switch (this) {
      case SportType.run:
        return Icons.directions_run_rounded;
      case SportType.bike:
        return Icons.directions_bike_rounded;
      case SportType.walk:
        return Icons.directions_walk_rounded;
    }
  }

  bool get prefersPaceMetric => this != SportType.bike;
}

enum SyncStatus {
  synced,
  pendingSync,
}

class RoutePoint {
  const RoutePoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
        'lat': latitude,
        'lng': longitude,
      };

  factory RoutePoint.fromJson(Map<String, dynamic> json) => RoutePoint(
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lng'] as num).toDouble(),
      );
}

class ActivitySession {
  const ActivitySession({
    required this.id,
    required this.userId,
    required this.userName,
    required this.sportType,
    required this.title,
    this.notes = '',
    required this.startedAt,
    required this.durationSeconds,
    required this.distanceKm,
    required this.calories,
    required this.routePoints,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String userId;
  final String userName;
  final SportType sportType;
  final String title;
  final String notes;
  final DateTime startedAt;
  final int durationSeconds;
  final double distanceKm;
  final int calories;
  final List<RoutePoint> routePoints;
  final SyncStatus syncStatus;

  double get avgSpeedKmh {
    if (durationSeconds <= 0 || distanceKm <= 0) return 0;
    return distanceKm / (durationSeconds / 3600.0);
  }

  int get paceSecondsPerKm {
    if (distanceKm <= 0.01 || durationSeconds <= 0) return 0;
    return (durationSeconds / distanceKm).round();
  }

  String get formattedDuration {
    final hours = durationSeconds ~/ 3600;
    final mins = (durationSeconds % 3600) ~/ 60;
    final secs = durationSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${mins.toString().padLeft(2, '0')}:'
          '${secs.toString().padLeft(2, '0')}';
    }
    return '${mins.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  String get formattedPaceOrSpeed {
    if (!sportType.prefersPaceMetric) {
      return '${avgSpeedKmh.toStringAsFixed(1)} km/j';
    }
    final pace = paceSecondsPerKm;
    if (pace <= 0) return "--'--\"/km";
    final m = pace ~/ 60;
    final s = pace % 60;
    return "$m'${s.toString().padLeft(2, '0')}\"/km";
  }

  ActivitySession copyWith({
    String? id,
    String? userId,
    String? userName,
    SportType? sportType,
    String? title,
    String? notes,
    DateTime? startedAt,
    int? durationSeconds,
    double? distanceKm,
    int? calories,
    List<RoutePoint>? routePoints,
    SyncStatus? syncStatus,
  }) {
    return ActivitySession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      sportType: sportType ?? this.sportType,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      startedAt: startedAt ?? this.startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
      calories: calories ?? this.calories,
      routePoints: routePoints ?? this.routePoints,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
