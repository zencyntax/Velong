import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import 'post_detail_screen.dart';
import 'social_controller.dart';

class SocialFeedScreen extends ConsumerStatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  ConsumerState<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends ConsumerState<SocialFeedScreen> {
  FeedScope _scope = FeedScope.public;

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(socialFeedProvider(_scope));

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(VeloSpace.l, VeloSpace.l, VeloSpace.l, VeloSpace.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TwoToneHeadline(
                    accent: 'Aktivitas',
                    rest: 'komunitas Velo',
                    accentColor: VeloColors.emberOrange,
                  ),
                  const SizedBox(height: VeloSpace.m),
                  SegmentedButton<FeedScope>(
                    segments: const [
                      ButtonSegment(value: FeedScope.public, label: Text('Publik')),
                      ButtonSegment(value: FeedScope.friends, label: Text('Teman')),
                    ],
                    selected: {_scope},
                    onSelectionChanged: (s) => setState(() => _scope = s.first),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => ref.invalidate(socialFeedProvider(_scope)),
                child: feedAsync.when(
                  loading: () => const Center(child: LoadingState(what: 'feed aktivitas')),
                  error: (e, _) => Center(
                    child: ErrorState(
                      what: 'feed aktivitas',
                      error: e,
                      onRetry: () => ref.invalidate(socialFeedProvider(_scope)),
                    ),
                  ),
                  data: (posts) {
                    if (posts.isEmpty) {
                      return ListView(
                        children: [
                          EmptyState(
                            icon: Icons.directions_run_rounded,
                            title: _scope == FeedScope.public
                                ? 'Belum ada postingan publik'
                                : 'Feed teman masih kosong',
                            message: _scope == FeedScope.public
                                ? 'Selesaikan olahraga pertamamu dan bagikan ke komunitas.'
                                : 'Tambahkan teman di tab Ranking untuk melihat aktivitas mereka.',
                          ),
                        ],
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(VeloSpace.l, 0, VeloSpace.l, VeloSpace.l),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: VeloSpace.m),
                      itemBuilder: (context, i) => _PostCard(post: posts[i]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerWidget {
  const _PostCard({required this.post});

  final ActivityPostView post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return VeloCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => PostDetailScreen(post: post)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: VeloColors.paperWhite,
                foregroundColor: VeloColors.graphite,
                child: Text(
                  post.displayName.isEmpty ? 'V' : post.displayName[0].toUpperCase(),
                  style: VeloText.label,
                ),
              ),
              const SizedBox(width: VeloSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.displayName, style: VeloText.label),
                    Text(
                      '@${post.username} • ${VeloFormat.relativeTime(post.createdAt)}',
                      style: VeloText.caption,
                    ),
                  ],
                ),
              ),
              if (post.authorStreak > 0)
                VeloTag(
                  label: '${post.authorStreak}d',
                  icon: Icons.local_fire_department_rounded,
                  foreground: VeloColors.emberOrange,
                ),
            ],
          ),
          if (post.caption.isNotEmpty) ...[
            const SizedBox(height: VeloSpace.m),
            Text(post.caption, style: VeloText.body),
          ],
          if (post.photoUrls.isNotEmpty) ...[
            const SizedBox(height: VeloSpace.m),
            ClipRRect(
              borderRadius: VeloRadius.all,
              child: Image.network(
                post.photoUrls.first,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ],
          const SizedBox(height: VeloSpace.m),
          Container(
            padding: const EdgeInsets.all(VeloSpace.m),
            decoration: BoxDecoration(
              color: VeloColors.paperWhite,
              borderRadius: VeloRadius.all,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MetricBlock(
                  value: VeloFormat.km(post.distanceMeters),
                  unit: 'km',
                  label: post.sportCode.toUpperCase(),
                  valueStyle: VeloText.headingSm,
                ),
                MetricBlock(
                  value: VeloFormat.duration(post.durationSec),
                  label: 'Durasi',
                  valueStyle: VeloText.headingSm,
                ),
                MetricBlock(
                  value: VeloFormat.pace(post.avgPaceSecKm),
                  unit: '/km',
                  label: 'Pace',
                  valueStyle: VeloText.headingSm,
                ),
              ],
            ),
          ),
          const SizedBox(height: VeloSpace.m),
          Row(
            children: [
              TextButton.icon(
                onPressed: () => ref.read(socialControllerProvider).toggleKudos(post.id),
                icon: Icon(
                  post.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: post.likedByMe ? VeloColors.emberOrange : VeloColors.graphite,
                ),
                label: Text('${post.kudosCount} Kudos'),
              ),
              const SizedBox(width: VeloSpace.m),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => PostDetailScreen(post: post)),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                label: Text('${post.commentsCount} Komentar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
