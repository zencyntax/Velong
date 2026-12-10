import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../tracker/domain/sport_type.dart';
import '../../tracker/domain/track_math.dart';
import 'fog_grid_service.dart';

class MysteryCheckpoint {
  const MysteryCheckpoint({
    required this.index,
    required this.point,
    required this.rewardXp,
    required this.rewardCoins,
    this.claimed = false,
  });

  final int index;
  final LatLng point;
  final int rewardXp;
  final int rewardCoins;
  final bool claimed;

  MysteryCheckpoint copyWith({bool? claimed}) => MysteryCheckpoint(
        index: index,
        point: point,
        rewardXp: rewardXp,
        rewardCoins: rewardCoins,
        claimed: claimed ?? this.claimed,
      );
}

class MysteryRoute {
  const MysteryRoute({
    required this.polyline,
    required this.checkpoints,
    required this.targetDistanceM,
    required this.snappedToRoads,
    required this.unexploredRatio,
  });

  final List<LatLng> polyline;
  final List<MysteryCheckpoint> checkpoints;
  final double targetDistanceM;
  final bool snappedToRoads;
  final double unexploredRatio;
}

/// Pure-Dart bearing & waypoint generator so tests can verify unexplored-cell
/// bias without network calls.
class MysteryRoutePlanner {
  /// Picks the bearing (0..345 in 15-deg steps) whose sector has the highest
  /// ratio of unexplored Fog-of-War cells.
  static double bestUnexploredBearing({
    required double startLat,
    required double startLng,
    required double targetDistanceM,
    required Set<String> exploredCells,
    int seed = 0,
  }) {
    final radius = (targetDistanceM / 3.2).clamp(250.0, 4500.0);
    var bestScore = -1.0;
    var bestBearing = (seed * 37 % 360).toDouble();

    for (var deg = 0; deg < 360; deg += 15) {
      var unexplored = 0;
      const samples = 6;
      for (var s = 1; s <= samples; s++) {
        final d = radius * (s / samples);
        final (lat, lng) = destinationPoint(startLat, startLng, deg.toDouble(), d);
        final cellId = FogCell.fromLatLng(lat, lng).id;
        if (!exploredCells.contains(cellId)) unexplored++;
      }
      final score = unexplored / samples;
      if (score > bestScore) {
        bestScore = score;
        bestBearing = deg.toDouble();
      }
    }
    return bestBearing;
  }

  /// Generates 3 triangular loop waypoints around [bestBearing] so the route
  /// returns near the start.
  static List<LatLng> buildLoopWaypoints({
    required double startLat,
    required double startLng,
    required double targetDistanceM,
    required Set<String> exploredCells,
    int seed = 0,
  }) {
    final bearing = bestUnexploredBearing(
      startLat: startLat,
      startLng: startLng,
      targetDistanceM: targetDistanceM,
      exploredCells: exploredCells,
      seed: seed,
    );
    // Approximate triangle perimeter ~= 3 * leg => leg ~= targetDistanceM / 3.1
    final legM = (targetDistanceM / 3.1).clamp(200.0, 5000.0);
    final (p1Lat, p1Lng) = destinationPoint(startLat, startLng, (bearing - 28) % 360, legM);
    final (p2Lat, p2Lng) = destinationPoint(startLat, startLng, (bearing + 28) % 360, legM);

    return [
      LatLng(startLat, startLng),
      LatLng(p1Lat, p1Lng),
      LatLng(p2Lat, p2Lng),
      LatLng(startLat, startLng),
    ];
  }

  /// Places 3 Mystery Checkpoints evenly along [polyline] (excluding start/end).
  static List<MysteryCheckpoint> placeCheckpoints(List<LatLng> polyline) {
    if (polyline.length < 4) return const [];
    final indices = [
      (polyline.length * 0.25).round().clamp(1, polyline.length - 2),
      (polyline.length * 0.50).round().clamp(1, polyline.length - 2),
      (polyline.length * 0.75).round().clamp(1, polyline.length - 2),
    ];
    return [
      for (var i = 0; i < indices.length; i++)
        MysteryCheckpoint(
          index: i + 1,
          point: polyline[indices[i]],
          rewardXp: 25 + i * 10,
          rewardCoins: 10 + i * 5,
        ),
    ];
  }
}

class MysteryRouteService {
  MysteryRouteService({http.Client? client, this.orsApiKey = ''})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String orsApiKey;

  Future<MysteryRoute> generate({
    required double startLat,
    required double startLng,
    required double targetDistanceM,
    required SportType sport,
    required Set<String> exploredCells,
    int seed = 0,
  }) async {
    final waypoints = MysteryRoutePlanner.buildLoopWaypoints(
      startLat: startLat,
      startLng: startLng,
      targetDistanceM: targetDistanceM,
      exploredCells: exploredCells,
      seed: seed,
    );

    List<LatLng>? snapped;
    if (orsApiKey.isNotEmpty) {
      snapped = await _snapViaOrs(waypoints, sport);
    }

    final polyline = snapped ?? _densifyStraight(waypoints);
    final checkpoints = MysteryRoutePlanner.placeCheckpoints(polyline);
    final ratio = _unexploredRatio(polyline, exploredCells);

    return MysteryRoute(
      polyline: polyline,
      checkpoints: checkpoints,
      targetDistanceM: targetDistanceM,
      snappedToRoads: snapped != null,
      unexploredRatio: ratio,
    );
  }

  Future<List<LatLng>?> _snapViaOrs(List<LatLng> waypoints, SportType sport) async {
    final profile = switch (sport) {
      SportType.ride => 'cycling-regular',
      SportType.run || SportType.walk => 'foot-walking',
    };
    final uri = Uri.parse('https://api.openrouteservice.org/v2/directions/$profile/geojson');
    try {
      final resp = await _client
          .post(
            uri,
            headers: {
              'Authorization': orsApiKey,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'coordinates': waypoints.map((p) => [p.longitude, p.latitude]).toList(),
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final features = data['features'] as List<dynamic>?;
      if (features == null || features.isEmpty) return null;
      final coords = (features.first['geometry']['coordinates'] as List<dynamic>);
      return coords
          .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();
    } catch (_) {
      return null;
    }
  }

  List<LatLng> _densifyStraight(List<LatLng> waypoints) {
    final out = <LatLng>[];
    for (var i = 0; i < waypoints.length - 1; i++) {
      final a = waypoints[i];
      final b = waypoints[i + 1];
      const steps = 10;
      for (var s = 0; s < steps; s++) {
        final t = s / steps;
        out.add(LatLng(
          a.latitude + (b.latitude - a.latitude) * t,
          a.longitude + (b.longitude - a.longitude) * t,
        ));
      }
    }
    out.add(waypoints.last);
    return out;
  }

  double _unexploredRatio(List<LatLng> poly, Set<String> explored) {
    if (poly.isEmpty) return 1.0;
    final cells = <String>{
      for (final p in poly) FogCell.fromLatLng(p.latitude, p.longitude).id,
    };
    if (cells.isEmpty) return 1.0;
    final fresh = cells.where((c) => !explored.contains(c)).length;
    return fresh / math.max(1, cells.length);
  }
}
