import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/map_explorer/domain/fog_grid_service.dart';
import 'package:velo/features/map_explorer/domain/mystery_route_service.dart';
import 'package:velo/features/tracker/domain/track_math.dart';

void main() {
  test('quantizes coordinates into ~50m grid cells and densifies track', () {
    final c = FogCell.fromLatLng(-6.2001, 106.8166);
    expect(FogCell.parse(c.id), equals(c));

    final cells = cellsForTrack([
      TrackPoint(lat: -6.2000, lng: 106.8160, time: DateTime(2026, 12, 1)),
      TrackPoint(lat: -6.2020, lng: 106.8160, time: DateTime(2026, 12, 1, 0, 2)),
    ]);
    expect(cells.length, greaterThanOrEqualTo(4));
  });

  test('MysteryRoutePlanner avoids heavily explored bearings', () {
    const startLat = -6.2000;
    const startLng = 106.8160;
    // Mark north sector (bearing 0) as explored
    final explored = <String>{};
    for (var d = 100.0; d <= 1200.0; d += 50.0) {
      final (lat, lng) = destinationPoint(startLat, startLng, 0, d);
      explored.add(FogCell.fromLatLng(lat, lng).id);
    }

    final chosen = MysteryRoutePlanner.bestUnexploredBearing(
      startLat: startLat,
      startLng: startLng,
      targetDistanceM: 3000,
      exploredCells: explored,
    );
    expect(chosen, isNot(0.0));

    final waypoints = MysteryRoutePlanner.buildLoopWaypoints(
      startLat: startLat,
      startLng: startLng,
      targetDistanceM: 3000,
      exploredCells: explored,
    );
    expect(waypoints.length, 4);
    expect(waypoints.first, equals(waypoints.last));
  });
}
