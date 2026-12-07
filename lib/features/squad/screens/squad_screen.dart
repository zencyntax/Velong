import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../data/models/squad_model.dart';
import '../providers/squad_provider.dart';

/// Matches Stitch AI `code (10).html`: Team header, collective target, segmented Leaderboard (with podium) & Feed.
class SquadScreen extends ConsumerStatefulWidget {
  const SquadScreen({super.key});

  @override
  ConsumerState<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends ConsumerState<SquadScreen> {
  int _tabIndex = 0;

  void _showCreateSquadDialog() {
    final controller = TextEditingController();
    ref.read(squadProvider.notifier).clearError();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(squadProvider);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Buat Squad Baru',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ajak teman bergabung dengan kode undangan unik yang dibuat otomatis.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nama Squad',
                      hintText: 'Contoh: Jakarta Pace Club',
                      errorText: state.errorMessage,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            final ok = await ref
                                .read(squadProvider.notifier)
                                .createSquad(controller.text);
                            if (ok && sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          },
                    child: const Text('Buat Squad'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showJoinSquadDialog() {
    final controller = TextEditingController();
    ref.read(squadProvider.notifier).clearError();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(squadProvider);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Gabung Squad',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masukkan kode undangan dari temanmu (contoh uji: VELO-2026 atau PAGI-901).',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'Kode Undangan',
                      hintText: 'VELO-2026',
                      errorText: state.errorMessage,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: state.isLoading
                        ? null
                        : () async {
                            final ok = await ref
                                .read(squadProvider.notifier)
                                .joinSquad(controller.text);
                            if (ok && sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          },
                    child: const Text('Gabung Sekarang'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmLeave(Squad squad) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Squad?'),
        content: Text(
          'Kamu bisa bergabung lagi kapan saja dengan kode ${squad.inviteCode}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(squadProvider.notifier).leaveSquad();
    }
  }

  @override
  Widget build(BuildContext context) {
    final squad = ref.watch(squadProvider).squad;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: squad == null
            ? _EmptySquadView(
                onCreate: _showCreateSquadDialog,
                onJoin: _showJoinSquadDialog,
              )
            : _JoinedSquadView(
                squad: squad,
                tabIndex: _tabIndex,
                onTabChanged: (index) => setState(() => _tabIndex = index),
                onLeave: () => _confirmLeave(squad),
              ),
      ),
    );
  }
}

class _EmptySquadView extends StatelessWidget {
  const _EmptySquadView({
    required this.onCreate,
    required this.onJoin,
  });

  final VoidCallback onCreate;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 108),
      children: [
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: palette.brandContainer,
              shape: BoxShape.circle,
              border: Border.all(color: palette.brandPrimary),
            ),
            child: Icon(
              Icons.groups_rounded,
              size: 48,
              color: palette.brandPrimary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Olahraga Lebih Seru Bareng Squad',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Kumpulkan poin mingguan bersama tim, pantau papan peringkat, dan saling semangati lewat linimasa aktivitas.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        VeloCard(
          onTap: onCreate,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: palette.brandContainer,
                child: Icon(Icons.add_rounded, color: palette.brandPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buat Squad Baru',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Buat nama tim dan bagikan kode undangan unik.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        VeloCard(
          onTap: onJoin,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: palette.dustyPurpleSoft,
                child: Icon(
                  Icons.group_add_rounded,
                  color: palette.dustyPurpleLight,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gabung Squad',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Masukkan kode undangan untuk masuk ke tim teman.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }
}

class _JoinedSquadView extends StatelessWidget {
  const _JoinedSquadView({
    required this.squad,
    required this.tabIndex,
    required this.onTabChanged,
    required this.onLeave,
  });

  final Squad squad;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final leaderboard = squad.sortedLeaderboard;
    final top3 = leaderboard.take(3).toList();
    final rest = leaderboard.length > 3 ? leaderboard.sublist(3) : <SquadMember>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 108),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    squad.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    '${squad.members.length} Anggota Aktif · Minggu Berjalan',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: squad.inviteCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text('Kode undangan ${squad.inviteCode} disalin.'),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.brandContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.content_copy_rounded,
                      size: 15,
                      color: palette.onBrandContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      squad.inviteCode,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: palette.onBrandContainer,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Keluar dari Squad',
              onPressed: onLeave,
              icon: Icon(
                Icons.logout_rounded,
                size: 20,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        VeloCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Target Kolektif Tim',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    '${squad.totalWeeklyPoints} / ${squad.weeklyGoalPoints} poin',
                    style: VeloTypography.tabularMetric(
                      Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: palette.brandPrimary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: squad.weeklyGoalProgress,
                  minHeight: 10,
                  backgroundColor: palette.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(palette.brandPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentButton(
                  label: 'Papan Peringkat',
                  selected: tabIndex == 0,
                  onTap: () => onTabChanged(0),
                ),
              ),
              Expanded(
                child: _SegmentButton(
                  label: 'Linimasa',
                  selected: tabIndex == 1,
                  onTap: () => onTabChanged(1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (tabIndex == 0) ...[
          if (top3.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (top3.length >= 2)
                  Expanded(
                    child: _PodiumCard(
                      rank: 2,
                      member: top3[1],
                      avatarBg: palette.hydrationContainer,
                      avatarFg: palette.hydrationAccent,
                    ),
                  ),
                if (top3.length >= 2) const SizedBox(width: 8),
                Expanded(
                  child: _PodiumCard(
                    rank: 1,
                    member: top3[0],
                    avatarBg: palette.brandPrimary,
                    avatarFg: palette.onBrandPrimary,
                    isFirst: true,
                  ),
                ),
                if (top3.length >= 3) const SizedBox(width: 8),
                if (top3.length >= 3)
                  Expanded(
                    child: _PodiumCard(
                      rank: 3,
                      member: top3[2],
                      avatarBg: palette.stepsContainer,
                      avatarFg: palette.stepsAccent,
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          ...List.generate(rest.length, (i) {
            final member = rest[i];
            final rank = i + 4;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VeloCard(
                borderColor:
                    member.isCurrentUser ? palette.brandPrimary : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '$rank',
                        style: VeloTypography.tabularMetric(
                          Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: palette.textSecondary,
                              ),
                        ),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        member.initials,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.textPrimary,
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        member.isCurrentUser
                            ? '${member.name} (Kamu)'
                            : member.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${member.weeklyDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else if (squad.feed.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Text('Belum ada aktivitas terbaru di squad ini.'),
            ),
          )
        else
          ...squad.feed.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VeloCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: palette.hydrationContainer,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        item.memberInitials,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.hydrationAccent,
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.memberName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${item.title} · ${item.sportType.label} · ${item.formattedDuration}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${item.distanceKm.toStringAsFixed(2).replaceAll('.', ',')} km',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: palette.brandPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? palette.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? palette.textPrimary : palette.textSecondary,
              ),
        ),
      ),
    );
  }
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({
    required this.rank,
    required this.member,
    required this.avatarBg,
    required this.avatarFg,
    this.isFirst = false,
  });

  final int rank;
  final SquadMember member;
  final Color avatarBg;
  final Color avatarFg;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isFirst ? 16 : 10,
      ),
      decoration: BoxDecoration(
        color: isFirst ? palette.brandContainer : palette.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFirst ? palette.coinGold : palette.borderSubtle,
        ),
      ),
      child: Column(
        children: [
          if (isFirst)
            Icon(
              Icons.emoji_events_rounded,
              size: 20,
              color: palette.onBrandContainer,
            )
          else
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.textPrimary,
                    ),
              ),
            ),
          const SizedBox(height: 6),
          Container(
            width: isFirst ? 48 : 40,
            height: isFirst ? 48 : 40,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              member.initials,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: avatarFg,
                  ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            member.name.split(' ').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isFirst
                      ? palette.onBrandContainer
                      : palette.textPrimary,
                ),
          ),
          Text(
            '${member.weeklyDistanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
            style: VeloTypography.tabularMetric(
              Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isFirst
                        ? palette.onBrandContainer
                        : palette.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
