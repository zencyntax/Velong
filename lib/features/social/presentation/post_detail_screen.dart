import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/velo_card.dart';
import 'social_controller.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.post});

  final ActivityPostView post;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref.read(socialControllerProvider).addComment(widget.post.id, _commentCtrl.text);
      _commentCtrl.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(describeError(e))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final commentsAsync = ref.watch(postCommentsProvider(p.id));
    final pts = p.routePoints.map((e) => LatLng(e.$1, e.$2)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(p.displayName)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(VeloSpace.l),
              children: [
                if (pts.length >= 2) ...[
                  ClipRRect(
                    borderRadius: VeloRadius.all,
                    child: SizedBox(
                      height: 190,
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: pts[pts.length ~/ 2],
                          initialZoom: 14.5,
                          interactionOptions:
                              const InteractionOptions(flags: InteractiveFlag.none),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: Env.osmTileUrl,
                            userAgentPackageName: Env.userAgentPackage,
                          ),
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                points: pts,
                                color: VeloColors.emberOrange,
                                strokeWidth: 5,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: VeloSpace.m),
                ],
                VeloCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.caption.isNotEmpty) ...[
                        Text(p.caption, style: VeloText.body),
                        const SizedBox(height: VeloSpace.m),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MetricBlock(value: VeloFormat.km(p.distanceMeters), unit: 'km', label: 'Jarak'),
                          MetricBlock(value: VeloFormat.duration(p.durationSec), label: 'Durasi'),
                          MetricBlock(value: '${p.sweatLossMl}', unit: 'ml', label: 'Keringat'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VeloSpace.l),
                const SectionTitle('Komentar'),
                commentsAsync.when(
                  loading: () => const LoadingState(what: 'komentar'),
                  error: (e, _) => ErrorState(what: 'komentar', error: e),
                  data: (comments) {
                    if (comments.isEmpty) {
                      return Text(
                        'Belum ada komentar. Beri semangat pertama!',
                        style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                      );
                    }
                    return Column(
                      children: [
                        for (final c in comments) ...[
                          VeloCard(
                            padding: const EdgeInsets.all(VeloSpace.m),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(c.displayName, style: VeloText.label),
                                    const SizedBox(width: VeloSpace.s),
                                    Text(
                                      VeloFormat.relativeTime(c.createdAt),
                                      style: VeloText.tiny,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(c.body, style: VeloText.bodySm),
                              ],
                            ),
                          ),
                          const SizedBox(height: VeloSpace.s),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(VeloSpace.m),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Tulis komentar semangat...',
                      ),
                    ),
                  ),
                  const SizedBox(width: VeloSpace.s),
                  FilledButton(
                    onPressed: _sending ? null : _send,
                    child: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
