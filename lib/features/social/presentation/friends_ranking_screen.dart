import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../gamification/presentation/gamification_controller.dart';
import '../domain/friend_ranking_model.dart';
import 'social_controller.dart';

class FriendsRankingScreen extends ConsumerStatefulWidget {
  const FriendsRankingScreen({super.key});

  @override
  ConsumerState<FriendsRankingScreen> createState() => _FriendsRankingScreenState();
}

class _FriendsRankingScreenState extends ConsumerState<FriendsRankingScreen> {
  RankingPeriod _period = RankingPeriod.weekly;
  RankingMetric _metric = RankingMetric.consistency;

  @override
  Widget build(BuildContext context) {
    final rankAsync = ref.watch(friendsRankingProvider((period: _period, metric: _metric)));
    final pendingAsync = ref.watch(pendingFriendRequestsProvider);
    final leagueAsync = ref.watch(leagueMembersProvider);
    final profile = ref.watch(profileProvider).value;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(friendsRankingProvider);
            ref.invalidate(pendingFriendRequestsProvider);
            ref.invalidate(leagueMembersProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(VeloSpace.l),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: TwoToneHeadline(
                      accent: 'Ranking',
                      rest: 'Teman & Liga',
                      accentColor: VeloColors.iris,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _addFriendDialog(context),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
              const SizedBox(height: VeloSpace.m),
              pendingAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (reqs) {
                  if (reqs.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle('Permintaan Pertemanan'),
                      for (final r in reqs) ...[
                        VeloCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('${r.displayName} (@${r.username})',
                                    style: VeloText.label),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(socialControllerProvider)
                                    .respondFriendRequest(r.id, accept: false),
                                child: const Text('Tolak'),
                              ),
                              FilledButton(
                                onPressed: () => ref
                                    .read(socialControllerProvider)
                                    .respondFriendRequest(r.id, accept: true),
                                child: const Text('Terima'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: VeloSpace.s),
                      ],
                      const SizedBox(height: VeloSpace.m),
                    ],
                  );
                },
              ),
              const SectionTitle('Friends Ranking'),
              SegmentedButton<RankingPeriod>(
                segments: [
                  for (final p in RankingPeriod.values)
                    ButtonSegment(value: p, label: Text(p.label)),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: VeloSpace.s),
              Wrap(
                spacing: VeloSpace.s,
                children: [
                  for (final m in RankingMetric.values)
                    ChoiceChip(
                      label: Text(m.label),
                      selected: _metric == m,
                      onSelected: (_) => setState(() => _metric = m),
                    ),
                ],
              ),
              const SizedBox(height: VeloSpace.m),
              rankAsync.when(
                loading: () => const LoadingState(what: 'ranking teman'),
                error: (e, _) => ErrorState(
                  what: 'ranking teman',
                  error: e,
                  onRetry: () => ref.invalidate(friendsRankingProvider),
                ),
                data: (entries) {
                  if (entries.isEmpty) {
                    return const EmptyState(
                      title: 'Belum ada teman di ranking',
                      message: 'Ketuk Tambah untuk mengundang teman via username.',
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        _RankTile(rank: i + 1, entry: entries[i], metric: _metric),
                        const SizedBox(height: VeloSpace.s),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: VeloSpace.l),
              SectionTitle(
                'Liga Mingguan (${profile?.activeLeagueTier.toUpperCase() ?? 'BRONZE'})',
              ),
              leagueAsync.when(
                loading: () => const LoadingState(what: 'liga mingguan'),
                error: (e, _) => ErrorState(what: 'liga mingguan', error: e),
                data: (members) {
                  if (members.isEmpty) {
                    return VeloCard(
                      child: Text(
                        'Selesaikan workout atau capai target minum untuk masuk papan Liga Mingguan.',
                        style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < members.length; i++) ...[
                        VeloCard(
                          color: members[i].isMe ? VeloColors.paperWhite : VeloColors.fog,
                          child: Row(
                            children: [
                              Text('#${i + 1}', style: VeloText.headingSm),
                              const SizedBox(width: VeloSpace.m),
                              Expanded(
                                child: Text(
                                  '${members[i].displayName} (@${members[i].username})',
                                  style: VeloText.label,
                                ),
                              ),
                              Text('${members[i].score} pts', style: VeloText.label),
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
      ),
    );
  }

  Future<void> _addFriendDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Teman'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Username teman',
            hintText: 'contoh: pelari_pagi',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                await ref.read(socialControllerProvider).sendFriendRequest(ctrl.text);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Permintaan pertemanan terkirim.')),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx)
                      .showSnackBar(SnackBar(content: Text(describeError(e))));
                }
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({required this.rank, required this.entry, required this.metric});

  final int rank;
  final FriendRankEntry entry;
  final RankingMetric metric;

  @override
  Widget build(BuildContext context) {
    final valueText = switch (metric) {
      RankingMetric.consistency => '${entry.consistencyPoints} pts',
      RankingMetric.distance => '${VeloFormat.km(entry.distanceMeters)} km',
      RankingMetric.streak => '${entry.currentStreak} hari',
    };

    return VeloCard(
      color: entry.isMe ? VeloColors.graphite : VeloColors.fog,
      child: Row(
        children: [
          Text(
            '#$rank',
            style: VeloText.headingSm.copyWith(
              color: entry.isMe ? VeloColors.emberOrange : VeloColors.graphite,
            ),
          ),
          const SizedBox(width: VeloSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.isMe ? '${entry.displayName} (Kamu)' : entry.displayName,
                  style: VeloText.label.copyWith(
                    color: entry.isMe ? VeloColors.paperWhite : VeloColors.graphite,
                  ),
                ),
                Text(
                  '@${entry.username}',
                  style: VeloText.caption.copyWith(
                    color: entry.isMe ? VeloColors.fog : VeloColors.graphiteSoft,
                  ),
                ),
              ],
            ),
          ),
          Text(
            valueText,
            style: VeloText.subheading.copyWith(
              color: entry.isMe ? VeloColors.paperWhite : VeloColors.graphite,
            ),
          ),
        ],
      ),
    );
  }
}
