import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../gamification/domain/consistency.dart';
import '../../hydrapet/domain/hydrapet_engine.dart';
import '../../hydrapet/presentation/hydrapet_card.dart';
import '../../social/presentation/publish_workout_sheet.dart';
import '../../story_card/presentation/story_card_sheet.dart';
import '../../tracker/presentation/workout_tracker_controller.dart';
import '../domain/profile_stats.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  StatsPeriod _period = StatsPeriod.weekly;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final bundleAsync = ref.watch(profileBundleProvider);
    final petAsync = ref.watch(hydraPetProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          if (profileAsync.value != null)
            IconButton(
              tooltip: 'Edit Profil',
              onPressed: () => _editProfileDialog(context, profileAsync.value!),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileProvider);
          ref.invalidate(profileBundleProvider);
          ref.invalidate(hydraPetProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(VeloSpace.l),
          children: [
            profileAsync.when(
              loading: () => const LoadingState(what: 'profil'),
              error: (e, _) => ErrorState(
                what: 'profil',
                error: e,
                onRetry: () => ref.invalidate(profileProvider),
              ),
              data: (profile) {
                if (profile == null) {
                  return const EmptyState(
                    title: 'Profil belum tersedia',
                    message: 'Silakan login ulang untuk memuat profil.',
                  );
                }
                final level = levelForXp(profile.xpTotal);
                final xpRatio = levelProgress(profile.xpTotal);
                final stage = PetStage.forBestStreak(profile.longestStreak);
                final nextStage = stage.next;
                final pet = petAsync.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VeloCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: VeloColors.emberOrange,
                                foregroundColor: VeloColors.paperWhite,
                                child: Text(
                                  profile.displayName.isEmpty
                                      ? 'V'
                                      : profile.displayName[0].toUpperCase(),
                                  style: VeloText.headingSm.copyWith(
                                    color: VeloColors.paperWhite,
                                  ),
                                ),
                              ),
                              const SizedBox(width: VeloSpace.m),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(profile.displayName, style: VeloText.subheading),
                                    Text('@${profile.username}', style: VeloText.caption),
                                  ],
                                ),
                              ),
                              VeloTag(
                                label: profile.activeLeagueTier.toUpperCase(),
                                background: VeloColors.paperWhite,
                                icon: Icons.emoji_events_outlined,
                              ),
                            ],
                          ),
                          const SizedBox(height: VeloSpace.m),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Level $level', style: VeloText.label),
                              Text('${profile.xpTotal} XP', style: VeloText.caption),
                            ],
                          ),
                          const SizedBox(height: VeloSpace.xs),
                          ClipRRect(
                            borderRadius: VeloRadius.all,
                            child: LinearProgressIndicator(
                              value: xpRatio,
                              minHeight: 10,
                              color: VeloColors.plum,
                              backgroundColor: VeloColors.paperWhite,
                            ),
                          ),
                          const SizedBox(height: VeloSpace.m),
                          Wrap(
                            spacing: VeloSpace.s,
                            runSpacing: VeloSpace.s,
                            children: [
                              VeloTag(
                                label: '${profile.weightKg.toStringAsFixed(0)} kg',
                                background: VeloColors.paperWhite,
                              ),
                              VeloTag(
                                label: 'Target ${VeloFormat.ml(profile.dailyWaterBaseMl)}',
                                background: VeloColors.paperWhite,
                              ),
                              VeloTag(
                                label: '${profile.coins} Koin',
                                background: VeloColors.paperWhite,
                                icon: Icons.monetization_on_outlined,
                              ),
                              VeloTag(
                                label: '${profile.streakShields} Shield',
                                background: VeloColors.paperWhite,
                                icon: Icons.shield_outlined,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VeloSpace.l),
                    const TwoToneHeadline(
                      accent: 'Statistik',
                      rest: 'Aktivitas Kamu',
                      accentColor: VeloColors.emberOrange,
                      style: VeloText.headingSm,
                    ),
                    const SizedBox(height: VeloSpace.m),
                    Wrap(
                      spacing: VeloSpace.s,
                      runSpacing: VeloSpace.s,
                      children: [
                        for (final p in StatsPeriod.values)
                          ChoiceChip(
                            label: Text(p.label),
                            selected: _period == p,
                            onSelected: (_) => setState(() => _period = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: VeloSpace.m),
                    bundleAsync.when(
                      loading: () => const LoadingState(what: 'statistik'),
                      error: (e, _) => ErrorState(
                        what: 'statistik',
                        error: e,
                        onRetry: () => ref.invalidate(profileBundleProvider),
                      ),
                      data: (bundle) {
                        final stats = aggregateWorkoutsForPeriod(bundle.workouts, _period);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            VeloCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      MetricBlock(
                                        value: VeloFormat.km(stats.distanceMeters),
                                        unit: 'km',
                                        label: 'Total Jarak (${_period.label})',
                                      ),
                                      MetricBlock(
                                        value: '${stats.sessions}',
                                        label: 'Sesi',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: VeloSpace.m),
                                  const Divider(),
                                  const SizedBox(height: VeloSpace.m),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      MetricBlock(
                                        value: VeloFormat.duration(stats.durationSec),
                                        label: 'Durasi',
                                        valueStyle: VeloText.headingSm,
                                      ),
                                      MetricBlock(
                                        value: VeloFormat.number(stats.calories),
                                        unit: 'kcal',
                                        label: 'Kalori',
                                        valueStyle: VeloText.headingSm,
                                      ),
                                      MetricBlock(
                                        value: VeloFormat.number(stats.sweatLossMl),
                                        unit: 'ml',
                                        label: 'Keringat',
                                        valueStyle: VeloText.headingSm,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: VeloSpace.m),
                            VeloCard(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  MetricBlock(
                                    value: '${profile.currentStreak}',
                                    unit: 'hari',
                                    label: 'Streak Aktif',
                                    valueStyle: VeloText.headingSm,
                                  ),
                                  MetricBlock(
                                    value: '${profile.longestStreak}',
                                    unit: 'hari',
                                    label: 'Rekor Terbaik',
                                    valueStyle: VeloText.headingSm,
                                  ),
                                  MetricBlock(
                                    value: '${bundle.exploredCellCount}',
                                    label: 'Sel Peta Terbuka',
                                    valueStyle: VeloText.headingSm,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: VeloSpace.l),
                            const SectionTitle('HydraPet & Evolusi'),
                            VeloCard(
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: VeloRadius.all,
                                    child: Container(
                                      width: 72,
                                      height: 72,
                                      color: VeloColors.paperWhite,
                                      child: Image.asset(
                                        petAssetPath(
                                          pet?.species ?? PetSpecies.tirta,
                                          stage,
                                        ),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.pets_rounded,
                                          color: VeloColors.skyBlue,
                                          size: 36,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: VeloSpace.m),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${pet?.petName ?? 'Tirta'} • Tahap ${stage.label}',
                                          style: VeloText.subheading,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          nextStage == null
                                              ? 'Sudah mencapai evolusi tertinggi (Hari 300)!'
                                              : 'Evolusi berikutnya: ${nextStage.label} di streak ${nextStage.minStreak} hari',
                                          style: VeloText.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (bundle.ownedItems.isNotEmpty) ...[
                              const SizedBox(height: VeloSpace.l),
                              const SectionTitle('Koleksi XP Shop'),
                              for (final item in bundle.ownedItems) ...[
                                VeloCard(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.name, style: VeloText.label),
                                            Text(
                                              'Jumlah: ${item.quantity}',
                                              style: VeloText.caption,
                                            ),
                                          ],
                                        ),
                                      ),
                                      OutlinedButton(
                                        onPressed: () => ref
                                            .read(profileControllerProvider)
                                            .toggleEquipItem(item.itemId, item.equipped),
                                        child: Text(item.equipped ? 'Dipakai' : 'Pakai'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: VeloSpace.s),
                              ],
                            ],
                            const SizedBox(height: VeloSpace.l),
                            const SectionTitle('Riwayat Olahraga'),
                            if (bundle.workouts.isEmpty)
                              const EmptyState(
                                title: 'Belum ada riwayat olahraga',
                                message: 'Mulai lari, sepeda, atau jalan di tab Track.',
                              )
                            else
                              for (final w in bundle.workouts.take(15)) ...[
                                VeloCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          VeloTag(
                                            label: w.sport.label,
                                            background: VeloColors.paperWhite,
                                          ),
                                          const SizedBox(width: VeloSpace.s),
                                          Text(
                                            VeloFormat.relativeTime(w.startedAt.toLocal()),
                                            style: VeloText.caption,
                                          ),
                                          const Spacer(),
                                          if (w.isMysteryRoute)
                                            const VeloTag(
                                              label: 'Mystery',
                                              background: VeloColors.paperWhite,
                                              foreground: VeloColors.iris,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: VeloSpace.m),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          MetricBlock(
                                            value: VeloFormat.km(w.distanceMeters),
                                            unit: 'km',
                                            label: 'Jarak',
                                            valueStyle: VeloText.headingSm,
                                          ),
                                          MetricBlock(
                                            value: VeloFormat.duration(w.durationSec),
                                            label: 'Durasi',
                                            valueStyle: VeloText.headingSm,
                                          ),
                                          MetricBlock(
                                            value: VeloFormat.pace(w.avgPaceSecPerKm),
                                            unit: '/km',
                                            label: 'Pace',
                                            valueStyle: VeloText.headingSm,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: VeloSpace.m),
                                      Wrap(
                                        spacing: VeloSpace.s,
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: () {
                                              showModalBottomSheet<void>(
                                                context: context,
                                                isScrollControlled: true,
                                                builder: (_) => PublishWorkoutSheet(
                                                  summary: _toSummary(w),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.public_rounded),
                                            label: const Text('Posting'),
                                          ),
                                          OutlinedButton.icon(
                                            onPressed: () {
                                              showModalBottomSheet<void>(
                                                context: context,
                                                isScrollControlled: true,
                                                builder: (_) => StoryCardSheet(
                                                  summary: _toSummary(w),
                                                  streakDays: profile.currentStreak,
                                                  petName: pet?.petName ?? 'Tirta',
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                                            label: const Text('Story Card'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: VeloSpace.s),
                              ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: VeloSpace.xl),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: VeloColors.signalDeep,
                        side: const BorderSide(color: VeloColors.signalDeep, width: 1.5),
                      ),
                      onPressed: () async {
                        Navigator.pop(context);
                        await ref.read(authControllerProvider).signOut();
                      },
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Keluar dari Akun'),
                    ),
                    const SizedBox(height: VeloSpace.l),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  CompletedWorkoutSummary _toSummary(WorkoutHistoryItem w) => CompletedWorkoutSummary(
        workoutId: w.id,
        sport: w.sport,
        durationSec: w.durationSec,
        distanceMeters: w.distanceMeters,
        avgPaceSecPerKm: w.avgPaceSecPerKm,
        calories: w.calories,
        sweatLossMl: w.sweatLossMl,
        routePoints: w.routePoints,
        checkpointsClaimed: w.checkpointsClaimed,
        isMysteryRoute: w.isMysteryRoute,
        syncedOnline: true,
      );

  Future<void> _editProfileDialog(BuildContext context, UserProfile profile) async {
    final nameCtrl = TextEditingController(text: profile.displayName);
    final weightCtrl = TextEditingController(text: profile.weightKg.toStringAsFixed(0));
    final waterCtrl = TextEditingController(text: profile.dailyWaterBaseMl.toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Tampilan'),
            ),
            const SizedBox(height: VeloSpace.m),
            TextField(
              controller: weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Berat Badan (kg)'),
            ),
            const SizedBox(height: VeloSpace.m),
            TextField(
              controller: waterCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target Minum Dasar (ml)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              await ref.read(profileControllerProvider).updateProfile(
                    displayName: nameCtrl.text.isEmpty ? profile.displayName : nameCtrl.text,
                    weightKg: double.tryParse(weightCtrl.text) ?? profile.weightKg,
                    dailyWaterBaseMl:
                        int.tryParse(waterCtrl.text) ?? profile.dailyWaterBaseMl,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
