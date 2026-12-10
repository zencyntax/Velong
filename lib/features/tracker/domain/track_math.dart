import 'dart:math' as math;

import 'sport_type.dart';

class TrackPoint {
  const TrackPoint({
    required this.lat,
    required this.lng,
    required this.time,
    this.altitude,
    this.accuracy = 0,
    this.speed,
  });

  final double lat;
  final double lng;
  final DateTime time;
  final double? altitude;
  final double accuracy;
  final double? speed;

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        't': time.toUtc().toIso8601String(),
        if (altitude != null) 'alt': altitude,
      };
}

const _earthRadiusM = 6371000.0;

double _rad(double deg) => deg * math.pi / 180.0;

/// Great-circle distance in meters.
double haversineMeters(double lat1, double lng1, double lat2, double lng2) {
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * _earthRadiusM * math.asin(math.min(1.0, math.sqrt(a)));
}

/// Point reached by travelling [distanceM] from (lat, lng) on [bearingDeg].
(double lat, double lng) destinationPoint(
  double lat,
  double lng,
  double bearingDeg,
  double distanceM,
) {
  final delta = distanceM / _earthRadiusM;
  final theta = _rad(bearingDeg);
  final phi1 = _rad(lat);
  final lambda1 = _rad(lng);
  final phi2 = math.asin(
    math.sin(phi1) * math.cos(delta) + math.cos(phi1) * math.sin(delta) * math.cos(theta),
  );
  final lambda2 = lambda1 +
      math.atan2(
        math.sin(theta) * math.sin(delta) * math.cos(phi1),
        math.cos(delta) - math.sin(phi1) * math.sin(phi2),
      );
  return (phi2 * 180 / math.pi, ((lambda2 * 180 / math.pi) + 540) % 360 - 180);
}

/// Live totals for a recording session. Filters out the GPS noise that
/// would otherwise inflate distance: inaccurate fixes, jitter while
/// standing still, and teleport spikes.
class TrackAccumulator {
  TrackAccumulator({required this.sport, this.maxAccuracyM = 25});

  final SportType sport;
  final double maxAccuracyM;

  /// Movement smaller than this between accepted fixes is treated as jitter.
  static const double jitterM = 3.0;

  /// Altitude changes below this are ignored when summing climb.
  static const double climbThresholdM = 2.0;

  final List<TrackPoint> accepted = [];
  double distanceM = 0;
  double elevationGainM = 0;
  double? _altitudeAnchor;

  int get rejectedCount => _rejected;
  int _rejected = 0;

  /// Returns true when the point was kept.
  bool add(TrackPoint p) {
    if (p.accuracy > maxAccuracyM) {
      _rejected++;
      return false;
    }
    if (accepted.isEmpty) {
      accepted.add(p);
      _altitudeAnchor = p.altitude;
      return true;
    }
    final last = accepted.last;
    final d = haversineMeters(last.lat, last.lng, p.lat, p.lng);
    final dt = p.time.difference(last.time).inMilliseconds / 1000.0;
    if (dt <= 0) {
      _rejected++;
      return false;
    }
    if (d / dt > sport.maxPlausibleSpeed) {
      _rejected++;
      return false;
    }
    if (d < jitterM) {
      return false;
    }
    accepted.add(p);
    distanceM += d;

    if (p.altitude != null) {
      final anchor = _altitudeAnchor ?? p.altitude!;
      final delta = p.altitude! - anchor;
      if (delta >= climbThresholdM) {
        elevationGainM += delta;
        _altitudeAnchor = p.altitude;
      } else if (delta <= -climbThresholdM) {
        _altitudeAnchor = p.altitude;
      }
    }
    return true;
  }
}

/// Average pace in seconds per km, or null before 50 m.
double? paceSecPerKm({required double distanceM, required int movingSec}) {
  if (distanceM < 50 || movingSec <= 0) return null;
  return movingSec / (distanceM / 1000.0);
}

/// MET-based energy estimate. MET scales with speed per sport, clamped to
/// the ranges in the Compendium of Physical Activities.
int estimateCalories({
  required SportType sport,
  required double distanceM,
  required int movingSec,
  required double weightKg,
}) {
  if (movingSec <= 0) return 0;
  final hours = movingSec / 3600.0;
  final kmh = (distanceM / 1000.0) / hours;
  final met = switch (sport) {
    SportType.run => kmh.clamp(6.0, 16.0) * 1.0,
    SportType.ride => (kmh * 0.35 + 1.0).clamp(4.0, 12.0),
    SportType.walk => (kmh * 0.8).clamp(2.5, 5.0),
  };
  return (met * weightKg * hours).round();
}
