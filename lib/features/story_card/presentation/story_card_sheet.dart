import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../tracker/presentation/workout_tracker_controller.dart';

class StoryCardSheet extends StatefulWidget {
  const StoryCardSheet({
    super.key,
    required this.summary,
    required this.streakDays,
    required this.petName,
  });

  final CompletedWorkoutSummary summary;
  final int streakDays;
  final String petName;

  @override
  State<StoryCardSheet> createState() => _StoryCardSheetState();
}

class _StoryCardSheetState extends State<StoryCardSheet> {
  final _repaintKey = GlobalKey();
  Color _accent = VeloColors.emberOrange;
  bool _exporting = false;

  Future<void> _exportAndShare() async {
    setState(() => _exporting = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/velo_story_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Latihan hari ini di Velo!',
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(VeloSpace.l, VeloSpace.s, VeloSpace.l, VeloSpace.l),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const TwoToneHeadline(
              accent: 'Story Card',
              rest: 'siap dibagikan',
              accentColor: VeloColors.emberOrange,
              style: VeloText.headingSm,
            ),
            const SizedBox(height: VeloSpace.m),
            Wrap(
              spacing: VeloSpace.s,
              children: [
                for (final c in const [
                  ('Ember', VeloColors.emberOrange),
                  ('Sky', VeloColors.skyBlue),
                  ('Iris', VeloColors.iris),
                  ('Verdant', VeloColors.verdantGreen),
                ])
                  ChoiceChip(
                    label: Text(c.$1),
                    selected: _accent == c.$2,
                    onSelected: (_) => setState(() => _accent = c.$2),
                  ),
              ],
            ),
            const SizedBox(height: VeloSpace.m),
            Center(
              child: RepaintBoundary(
                key: _repaintKey,
                child: AspectRatio(
                  aspectRatio: 9 / 14,
                  child: Container(
                    padding: const EdgeInsets.all(VeloSpace.l),
                    decoration: BoxDecoration(
                      color: VeloColors.paperWhite,
                      borderRadius: VeloRadius.all,
                      border: Border.all(color: VeloColors.hairline, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _accent,
                                borderRadius: VeloRadius.all,
                              ),
                              child: Text(
                                'VELO • ${s.sport.label.toUpperCase()}',
                                style: VeloText.caption.copyWith(color: VeloColors.paperWhite),
                              ),
                            ),
                            const Spacer(),
                            VeloTag(
                              label: '${widget.streakDays}d Streak',
                              background: VeloColors.fog,
                              icon: Icons.local_fire_department_rounded,
                            ),
                          ],
                        ),
                        const SizedBox(height: VeloSpace.l),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(VeloSpace.m),
                            decoration: BoxDecoration(
                              color: VeloColors.fog,
                              borderRadius: VeloRadius.all,
                            ),
                            child: CustomPaint(
                              painter: _RoutePreviewPainter(s.routePoints, _accent),
                            ),
                          ),
                        ),
                        const SizedBox(height: VeloSpace.l),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            MetricBlock(
                              value: VeloFormat.km(s.distanceMeters),
                              unit: 'km',
                              label: 'Jarak',
                            ),
                            MetricBlock(
                              value: VeloFormat.duration(s.durationSec),
                              label: 'Durasi',
                            ),
                            MetricBlock(
                              value: '+${s.sweatLossMl}',
                              unit: 'ml',
                              label: 'Sweat Debt',
                            ),
                          ],
                        ),
                        const SizedBox(height: VeloSpace.m),
                        Text(
                          'Didampingi ${widget.petName} • Rehidrasi aktif',
                          style: VeloText.caption,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: VeloSpace.l),
            FilledButton.icon(
              onPressed: _exporting ? null : _exportAndShare,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(_exporting ? 'Menyiapkan PNG...' : 'Bagikan Story Card'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePreviewPainter extends CustomPainter {
  _RoutePreviewPainter(this.points, this.color);

  final List<dynamic> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(16, size.height * 0.7),
        Offset(size.width - 16, size.height * 0.3),
        paint,
      );
      return;
    }

    double minLat = double.infinity, maxLat = -double.infinity;
    double minLng = double.infinity, maxLng = -double.infinity;
    for (final p in points) {
      final lat = p.latitude as double;
      final lng = p.longitude as double;
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    final dLat = (maxLat - minLat).abs() < 1e-6 ? 1e-4 : (maxLat - minLat);
    final dLng = (maxLng - minLng).abs() < 1e-6 ? 1e-4 : (maxLng - minLng);

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final lat = points[i].latitude as double;
      final lng = points[i].longitude as double;
      final x = ((lng - minLng) / dLng) * (size.width - 24) + 12;
      final y = (1 - (lat - minLat) / dLat) * (size.height - 24) + 12;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RoutePreviewPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.points.length != points.length;
}
