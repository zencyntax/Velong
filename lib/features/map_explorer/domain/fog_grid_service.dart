import 'dart:math' as math;

import '../../tracker/domain/track_math.dart';

/// Map cell roughly 55 x 55 m near the equator (1/2000 of a degree).
/// Small enough that one street lights up, large enough that a few hundred
/// cells cover a neighborhood.
class FogCell {
  const FogCell(this.latIdx, this.lngIdx);

  final int latIdx;
  final int lngIdx;

  static const double cellsPerDegree = 2000;

  factory FogCell.fromLatLng(double lat, double lng) => FogCell(
        (lat * cellsPerDegree).floor(),
        (lng * cellsPerDegree).floor(),
      );

  factory FogCell.parse(String id) {
    final parts = id.split(':');
    return FogCell(int.parse(parts[0]), int.parse(parts[1]));
  }

  String get id => '$latIdx:$lngIdx';

  double get south => latIdx / cellsPerDegree;
  double get north => (latIdx + 1) / cellsPerDegree;
  double get west => lngIdx / cellsPerDegree;
  double get east => (lngIdx + 1) / cellsPerDegree;
  double get centerLat => (latIdx + 0.5) / cellsPerDegree;
  double get centerLng => (lngIdx + 0.5) / cellsPerDegree;

  @override
  bool operator ==(Object other) =>
      other is FogCell && other.latIdx == latIdx && other.lngIdx == lngIdx;

  @override
  int get hashCode => Object.hash(latIdx, lngIdx);
}

/// Cells touched by a track. Densifies long gaps between fixes so a fast
/// ride does not skip the cells in between.
Set<String> cellsForTrack(List<TrackPoint> points, {double stepM = 20}) {
  final cells = <String>{};
  for (var i = 0; i < points.length; i++) {
    final p = points[i];
    cells.add(FogCell.fromLatLng(p.lat, p.lng).id);
    if (i == 0) continue;
    final prev = points[i - 1];
    final d = haversineMeters(prev.lat, prev.lng, p.lat, p.lng);
    if (d <= stepM) continue;
    final steps = (d / stepM).ceil();
    for (var s = 1; s < steps; s++) {
      final t = s / steps;
      final lat = prev.lat + (p.lat - prev.lat) * t;
      final lng = prev.lng + (p.lng - prev.lng) * t;
      cells.add(FogCell.fromLatLng(lat, lng).id);
    }
  }
  return cells;
}

/// Share of cells inside a square of [radiusM] around a center that are
/// explored. Used for the "area terbuka" figure on the map.
double explorationShare({
  required double centerLat,
  required double centerLng,
  required double radiusM,
  required Set<String> explored,
}) {
  final center = FogCell.fromLatLng(centerLat, centerLng);
  final latSpan = (radiusM / 111320 * FogCell.cellsPerDegree).ceil();
  final lngSpan =
      (radiusM / (111320 * math.cos(centerLat * math.pi / 180)) * FogCell.cellsPerDegree).ceil();
  var total = 0;
  var open = 0;
  for (var a = -latSpan; a <= latSpan; a++) {
    for (var b = -lngSpan; b <= lngSpan; b++) {
      total++;
      if (explored.contains('${center.latIdx + a}:${center.lngIdx + b}')) open++;
    }
  }
  return total == 0 ? 0 : open / total;
}
