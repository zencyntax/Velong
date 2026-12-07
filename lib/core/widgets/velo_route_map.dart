import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/models/activity_session_model.dart';
import '../theme/velo_colors.dart';

/// Interactive route map styled to match the Stitch AI dark/light vector aesthetic,
/// with optional OpenStreetMap tile overlay when online.
class VeloRouteMap extends StatelessWidget {
  const VeloRouteMap({
    super.key,
    required this.points,
    this.center,
    this.zoom = 15.2,
    this.interactive = true,
    this.showTiles = true,
    this.borderRadius = 20,
  });

  final List<RoutePoint> points;
  final RoutePoint? center;
  final double zoom;
  final bool interactive;
  final bool showTiles;
  final double borderRadius;

  static const _defaultCenter = LatLng(-6.2088, 106.8456);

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
            : _defaultCenter);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StitchVectorMapPainter(
              background: palette.bgPrimary,
              streetColor: palette.surfaceCard,
              avenueColor: palette.surfaceElevated,
              parkColor: palette.dustyPurpleSoft,
              waterColor: palette.hydrationContainer,
            ),
          ),
          FlutterMap(
            options: MapOptions(
              initialCenter: mapCenter,
              initialZoom: zoom,
              interactionOptions: InteractionOptions(
                flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
              ),
            ),
            children: [
              if (showTiles)
                Opacity(
                  opacity: Theme.of(context).brightness == Brightness.dark
                      ? 0.25
                      : 0.75,
                  child: TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'app.velo.fitness',
                    evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                  ),
                ),
              if (latLngs.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: latLngs,
                      strokeWidth: 5.5,
                      color: palette.brandPrimary,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (latLngs.isNotEmpty)
                    Marker(
                      point: latLngs.first,
                      width: 18,
                      height: 18,
                      child: _RoutePin(
                        color: palette.dustyPurpleLight,
                        borderColor: palette.bgPrimary,
                      ),
                    ),
                  if (latLngs.length > 1)
                    Marker(
                      point: latLngs.last,
                      width: 28,
                      height: 28,
                      child: _RoutePin(
                        color: palette.brandPrimary,
                        borderColor: palette.bgPrimary,
                        pulsing: true,
                      ),
                    ),
                  if (latLngs.isEmpty)
                    Marker(
                      point: mapCenter,
                      width: 34,
                      height: 34,
                      child: _RoutePin(
                        color: palette.brandPrimary,
                        borderColor: palette.bgPrimary,
                        pulsing: true,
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
    this.pulsing = false,
  });

  final Color color;
  final Color borderColor;
  final bool pulsing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: pulsing ? color.withValues(alpha: 0.24) : Colors.transparent,
      ),
      padding: EdgeInsets.all(pulsing ? 6 : 1),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: borderColor, width: 2.5),
        ),
      ),
    );
  }
}

class _StitchVectorMapPainter extends CustomPainter {
  const _StitchVectorMapPainter({
    required this.background,
    required this.streetColor,
    required this.avenueColor,
    required this.parkColor,
    required this.waterColor,
  });

  final Color background;
  final Color streetColor;
  final Color avenueColor;
  final Color parkColor;
  final Color waterColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    // Subtle blocks like Stitch SVG
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.52,
          size.height * 0.24,
          size.width * 0.22,
          size.height * 0.16,
        ),
        const Radius.circular(12),
      ),
      Paint()..color = parkColor.withValues(alpha: 0.75),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.06,
          size.height * 0.48,
          size.width * 0.13,
          size.height * 0.18,
        ),
        const Radius.circular(10),
      ),
      Paint()..color = waterColor.withValues(alpha: 0.75),
    );

    final streetPaint = Paint()
      ..color = streetColor
      ..strokeWidth = 6;
    for (final yRatio in [0.22, 0.45, 0.68, 0.86]) {
      final y = size.height * yRatio;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), streetPaint);
    }
    for (final xRatio in [0.20, 0.48, 0.78]) {
      final x = size.width * xRatio;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), streetPaint);
    }

    final avenuePaint = Paint()
      ..color = avenueColor
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.06, size.height * 0.92),
      Offset(size.width * 0.88, size.height * 0.15),
      avenuePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StitchVectorMapPainter oldDelegate) =>
      oldDelegate.background != background ||
      oldDelegate.streetColor != streetColor;
}
