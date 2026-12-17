import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../gamification/domain/streak_engine.dart';
import '../../hydration/presentation/hydration_controller.dart';
import '../domain/hydrapet_engine.dart';

class HydraPetRecord {
  const HydraPetRecord({
    required this.petName,
    required this.species,
    required this.level,
    required this.xp,
    required this.equippedGear,
  });

  final String petName;
  final PetSpecies species;
  final int level;
  final int xp;
  final List<String> equippedGear;
}

final hydraPetProvider = FutureProvider<HydraPetRecord>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) {
    return const HydraPetRecord(
      petName: 'Tirta',
      species: PetSpecies.tirta,
      level: 1,
      xp: 0,
      equippedGear: [],
    );
  }
  final row = await client.from('hydrapet_states').select().eq('user_id', user.id).maybeSingle();
  if (row == null) {
    return const HydraPetRecord(
      petName: 'Tirta',
      species: PetSpecies.tirta,
      level: 1,
      xp: 0,
      equippedGear: [],
    );
  }
  return HydraPetRecord(
    petName: (row['pet_name'] as String?) ?? 'Tirta',
    species: PetSpecies.fromCode(row['species'] as String?),
    level: (row['level'] as num?)?.toInt() ?? 1,
    xp: (row['xp'] as num?)?.toInt() ?? 0,
    equippedGear: ((row['equipped_gear'] as List<dynamic>?) ?? const []).cast<String>(),
  );
});

Future<void> syncHomeWidgetSnapshot({
  required String petName,
  required PetMood mood,
  required int streakDays,
  required int consumedMl,
  required int targetMl,
}) async {
  try {
    await HomeWidget.saveWidgetData('velo_pet_name', petName);
    await HomeWidget.saveWidgetData('velo_pet_mood', mood.label);
    await HomeWidget.saveWidgetData('velo_streak', streakDays);
    await HomeWidget.saveWidgetData('velo_water', '$consumedMl/$targetMl ml');
    await HomeWidget.updateWidget(androidName: 'VeloHomeWidgetProvider');
  } catch (_) {
    // HomeWidget is a no-op when native receiver isn't registered or in tests.
  }
}

class HydraPetCard extends ConsumerWidget {
  const HydraPetCard({
    super.key,
    required this.summary,
    required this.streakView,
    required this.shields,
    required this.longestStreak,
  });

  final DailySummaryState summary;
  final StreakView streakView;
  final int shields;
  final int longestStreak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final pet = ref.watch(hydraPetProvider).value ??
        const HydraPetRecord(
          petName: 'Tirta',
          species: PetSpecies.tirta,
          level: 1,
          xp: 0,
          equippedGear: [],
        );

    final mood = computePetMood(PetInput(
      hydrationRatio: summary.hydration.ratio,
      status: summary.dehydrationStatus,
      readinessScore: summary.readiness.score,
      workoutDoneToday: summary.trainingDone,
      recoveryDoneToday: summary.recoveryDone,
      now: DateTime.now(),
    ));
    final bestStreak = longestStreak > (profile?.longestStreak ?? 0)
        ? longestStreak
        : (profile?.longestStreak ?? 0);
    final stage = PetStage.forBestStreak(bestStreak);
    final nextStage = stage.next;

    final cardTint = switch (pet.species) {
      PetSpecies.tirta => const Color(0xFFEDF7FC),
      PetSpecies.lumo => const Color(0xFFEEF8F1),
      PetSpecies.koral => const Color(0xFFFFF1EB),
    };

    final accent = switch (pet.species) {
      PetSpecies.tirta => VeloColors.skyBlue,
      PetSpecies.lumo => VeloColors.verdantGreen,
      PetSpecies.koral => VeloColors.emberOrange,
    };

    return VeloCard(
      color: cardTint,
      padding: const EdgeInsets.all(VeloSpace.m),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 176),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _PetAvatar(species: pet.species, stage: stage, mood: mood, accent: accent),
          const SizedBox(width: VeloSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      pet.petName,
                      style: VeloText.headingSm.copyWith(fontSize: 20, height: 1.15),
                    ),
                    VeloTag(
                      label: stage.label,
                      background: VeloColors.paperWhite,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: VeloColors.emberOrange,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${streakView.displayCount} Hari Streak',
                        style: VeloText.caption.copyWith(
                          fontSize: 12.5,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          color: VeloColors.graphite,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                VeloTag(
                  label: '$shields Shield',
                  background: VeloColors.paperWhite,
                  icon: Icons.shield_outlined,
                ),
                const SizedBox(height: 6),
                Text(
                  nextStage == null
                      ? 'Evolusi maksimal tercapai'
                      : 'Menuju ${nextStage.label} ($bestStreak/${nextStage.minStreak} hari)',
                  style: VeloText.tiny.copyWith(
                    fontSize: 11.5,
                    height: 1.35,
                    color: VeloColors.graphiteSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _PetAvatar extends StatelessWidget {
  const _PetAvatar({
    required this.species,
    required this.stage,
    required this.mood,
    required this.accent,
  });

  final PetSpecies species;
  final PetStage stage;
  final PetMood mood;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final icon = switch (species) {
      PetSpecies.tirta => Icons.water_drop_rounded,
      PetSpecies.lumo => Icons.eco_rounded,
      PetSpecies.koral => Icons.pets_rounded,
    };
    final size = switch (stage) {
      PetStage.egg => 42.0,
      PetStage.baby => 48.0,
      PetStage.junior => 54.0,
      PetStage.adult => 58.0,
      PetStage.elite => 60.0,
      PetStage.legend => 62.0,
      PetStage.mythic => 66.0,
    };

    return SizedBox(
      width: 166,
      height: 176,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -10,
            top: -8,
            bottom: -8,
            width: 188,
            child: Image.asset(
              petAssetPath(species, stage),
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
              errorBuilder: (_, _, _) => Image.asset(
                petAssetFallbackPath(species, stage),
                fit: BoxFit.contain,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    stage == PetStage.egg ? Icons.egg_rounded : icon,
                    size: size,
                    color: accent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
