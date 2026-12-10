import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/models/activity_session_model.dart';
import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

class VeloRouteMap extends StatelessWidget {
  const VeloRouteMap({
    super.key,
    required this.points,
    this.center,
    this.zoom = 15.2,
    this.interactive = true,
    this.showTiles = true,
    this.borderRadius = VeloTheme.radius,
    this.mapController,
  });

  final List<RoutePoint> points;
  final RoutePoint? center;
  final double zoom;
  final bool interactive;
  final bool showTiles;
  final double borderRadius;
  final MapController? mapController;

  static const defaultCenter = LatLng(-6.2088, 106.8456);

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final latLngs = points
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);

    final mapCenter = latLngs.isNotEmpty
        ? latLngs.last
        : (center != null
            ? LatLng(center!.latitude, center!.longitude)
            : defaultCenter);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _MapCanvasPainter(
              background: palette.surfaceElevated,
              roadColor: palette.bgPrimary,
              parkColor: palette.stepsContainer,
              waterColor: palette.hydrationContainer,
            ),
          ),
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: mapCenter,
              initialZoom: zoom,
              interactionOptions: InteractionOptions(
                flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
              ),
            ),
            children: [
              if (showTiles)
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'app.velo.fitness',
                  evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                ),
              if (latLngs.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: latLngs,
                      strokeWidth: 5,
                      color: palette.brandAccent,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (latLngs.isNotEmpty)
                    Marker(
                      point: latLngs.first,
                      width: 16,
                      height: 16,
                      child: _RoutePin(
                        color: palette.stepsText,
                        borderColor: palette.bgPrimary,
                      ),
                    ),
                  if (latLngs.length > 1)
                    Marker(
                      point: latLngs.last,
                      width: 18,
                      height: 18,
                      child: _RoutePin(
                        color: palette.brandAccent,
                        borderColor: palette.bgPrimary,
                      ),
                    ),
                  if (latLngs.isEmpty)
                    Marker(
                      point: mapCenter,
                      width: 18,
                      height: 18,
                      child: _RoutePin(
                        color: palette.brandAccent,
                        borderColor: palette.bgPrimary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoutePin extends StatelessWidget {
  const _RoutePin({
    required this.color,
    required this.borderColor,
  });

  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: borderColor, width: 2.5),
      ),
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  const _MapCanvasPainter({
    required this.background,
    required this.roadColor,
    required this.parkColor,
    required this.waterColor,
  });

  final Color background;
  final Color roadColor;
  final Color parkColor;
  final Color waterColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.22,
          size.width * 0.24,
          size.height * 0.22,
        ),
        const Radius.circular(18),
      ),
      Paint()..color = parkColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.08,
          size.height * 0.52,
          size.width * 0.16,
          size.height * 0.22,
        ),
        const Radius.circular(18),
      ),
      Paint()..color = waterColor,
    );

    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(0, size.height * 0.34),
      Offset(size.width, size.height * 0.34),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.72),
      Offset(size.width, size.height * 0.72),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.35, 0),
      Offset(size.width * 0.35, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.12, size.height * 0.9),
      Offset(size.width * 0.86, size.height * 0.14),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.roadColor != roadColor;
}
