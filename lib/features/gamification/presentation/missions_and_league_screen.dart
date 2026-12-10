import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/consistency.dart';
import 'gamification_controller.dart';

class MissionsAndShopScreen extends ConsumerWidget {
  const MissionsAndShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final missionsAsync = ref.watch(missionsProvider);
    final shopAsync = ref.watch(shopItemsProvider);
    final duoAsync = ref.watch(duoStreakProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(missionsProvider);
            ref.invalidate(shopItemsProvider);
            ref.invalidate(profileProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(VeloSpace.l),
            children: [
              const TwoToneHeadline(
                accent: 'Misi',
                rest: '& XP Shop',
                accentColor: VeloColors.plum,
              ),
              const SizedBox(height: VeloSpace.s),
              profileAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (p) {
                  if (p == null) return const SizedBox.shrink();
                  final level = levelForXp(p.xpTotal);
                  return Wrap(
                    spacing: VeloSpace.s,
                    runSpacing: VeloSpace.s,
                    children: [
                      VeloTag(
                        label: 'Level $level (${p.xpTotal} XP)',
                        background: VeloColors.fog,
                        icon: Icons.bolt_rounded,
                      ),
                      VeloTag(
                        label: '${p.coins} Koin',
                        background: VeloColors.fog,
                        icon: Icons.monetization_on_outlined,
                      ),
                      VeloTag(
                        label: '${p.streakShields} Shield',
                        background: VeloColors.fog,
                        icon: Icons.shield_outlined,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: VeloSpace.l),
              SectionTitle(
                'Duo Streak',
                trailing: TextButton(
                  onPressed: () => _inviteDuoDialog(context, ref),
                  child: const Text('Ajak Teman'),
                ),
              ),
              duoAsync.when(
                loading: () => const LoadingState(what: 'Duo Streak'),
                error: (e, _) => ErrorState(
                  what: 'Duo Streak',
                  error: e,
                  onRetry: () => ref.invalidate(duoStreakProvider),
                ),
                data: (duos) {
                  if (duos.isEmpty) {
                    return VeloCard(
                      child: Text(
                        'Belum ada Duo Streak. Ajak 1 teman untuk jaga api streak bersama tiap hari.',
                        style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final d in duos) ...[
                        VeloCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: VeloColors.emberOrange,
                                size: 32,
                              ),
                              const SizedBox(width: VeloSpace.m),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${d.partnerName} (@${d.partnerUsername})',
                                      style: VeloText.label,
                                    ),
                                    Text(
                                      d.partnerDoneToday
                                          ? 'Partner sudah aman hari ini'
                                          : 'Partner belum menyelesaikan hari ini',
                                      style: VeloText.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text('${d.currentStreak} hari', style: VeloText.headingSm),
                            ],
                          ),
                        ),
                        const SizedBox(height: VeloSpace.s),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: VeloSpace.l),
              const SectionTitle('Misi Harian & Mingguan'),
              missionsAsync.when(
                loading: () => const LoadingState(what: 'misi'),
                error: (e, _) => ErrorState(
                  what: 'misi',
                  error: e,
                  onRetry: () => ref.invalidate(missionsProvider),
                ),
                data: (missions) {
                  if (missions.isEmpty) {
                    return const EmptyState(
                      title: 'Belum ada misi',
                      message: 'Tarik ke bawah untuk memuat ulang daftar misi.',
                    );
                  }
                  return Column(
                    children: [
                      for (final m in missions) ...[
                        VeloCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  VeloTag(
                                    label: m.cadence == 'weekly'
                                        ? 'Mingguan'
                                        : (m.cadence == 'recovery' ? 'Pemulihan' : 'Harian'),
                                    background: VeloColors.paperWhite,
                                  ),
                                  const Spacer(),
                                  Text(
                                    '+${m.rewardXp} XP • ${m.rewardCoins} Koin',
                                    style: VeloText.caption.copyWith(color: VeloColors.iris),
                                  ),
                                ],
                              ),
                              const SizedBox(height: VeloSpace.s),
                              Text(m.title, style: VeloText.subheading),
                              Text(
                                m.description,
                                style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                              ),
                              const SizedBox(height: VeloSpace.m),
                              ClipRRect(
                                borderRadius: VeloRadius.all,
                                child: LinearProgressIndicator(
                                  value: m.ratio,
                                  minHeight: 10,
                                  color: m.isCompleted
                                      ? VeloColors.verdantGreen
                                      : VeloColors.emberOrange,
                                  backgroundColor: VeloColors.paperWhite,
                                ),
                              ),
                              const SizedBox(height: VeloSpace.s),
                              Row(
                                children: [
                                  Text(
                                    '${m.progressValue} / ${m.targetValue}',
                                    style: VeloText.caption,
                                  ),
                                  const Spacer(),
                                  if (m.isClaimed)
                                    const VeloTag(
                                      label: 'Diklaim',
                                      background: VeloColors.paperWhite,
                                      foreground: VeloColors.verdantGreen,
                                      icon: Icons.check_circle_outline_rounded,
                                    )
                                  else if (m.isCompleted)
                                    FilledButton(
                                      onPressed: () async {
                                        await ref
                                            .read(gamificationControllerProvider)
                                            .claimMission(m.id);
                                      },
                                      child: const Text('Klaim'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: VeloSpace.m),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: VeloSpace.l),
              const SectionTitle('XP Shop'),
              shopAsync.when(
                loading: () => const LoadingState(what: 'XP Shop'),
                error: (e, _) => ErrorState(what: 'XP Shop', error: e),
                data: (items) => Column(
                  children: [
                    for (final item in items) ...[
                      VeloCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, style: VeloText.label),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.description,
                                    style: VeloText.caption,
                                  ),
                                  if (item.ownedQty > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        'Dimiliki: ${item.ownedQty}',
                                        style: VeloText.tiny.copyWith(
                                          color: VeloColors.verdantGreen,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: VeloSpace.m),
                            OutlinedButton(
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(gamificationControllerProvider)
                                      .buyItem(item.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('${item.name} berhasil dibeli!')),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(describeError(e))),
                                    );
                                  }
                                }
                              },
                              child: Text('${item.priceCoins} Koin'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VeloSpace.s),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _inviteDuoDialog(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajak Duo Streak'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Username teman',
            hintText: 'tanpa tanda @',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              try {
                await ref
                    .read(gamificationControllerProvider)
                    .startDuoStreakWithUsername(ctrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx)
                      .showSnackBar(SnackBar(content: Text(describeError(e))));
                }
              }
            },
            child: const Text('Mulai'),
          ),
        ],
      ),
    );
  }
}
