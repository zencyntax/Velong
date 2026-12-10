import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/presentation/auth_controller.dart';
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
  const HydraPetCard({super.key, required this.summary});

  final DailySummaryState summary;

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
    final stage = PetStage.forBestStreak(profile?.longestStreak ?? 0);

    final accent = switch (mood) {
      PetMood.thriving => VeloColors.verdantGreen,
      PetMood.active => VeloColors.emberOrange,
      PetMood.thirsty => VeloColors.skyBlue,
      PetMood.sleepy => VeloColors.mistBlue,
      PetMood.exhausted => VeloColors.signalRedOrange,
    };

    return VeloCard(
      color: VeloColors.fog,
      child: Row(
        children: [
          _PetAvatar(species: pet.species, stage: stage, mood: mood, accent: accent),
          const SizedBox(width: VeloSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(pet.petName, style: VeloText.subheading),
                    const SizedBox(width: VeloSpace.s),
                    VeloTag(
                      label: stage.label,
                      background: VeloColors.paperWhite,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                VeloTag(
                  label: mood.label,
                  background: VeloColors.paperWhite,
                  foreground: VeloColors.graphite,
                ),
                const SizedBox(height: VeloSpace.s),
                Text(
                  petLine(mood, remainingMl: summary.hydration.remainingMl),
                  style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
                ),
              ],
            ),
          ),
        ],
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
      PetStage.egg => 32.0,
      PetStage.baby => 38.0,
      PetStage.junior => 44.0,
      PetStage.adult => 48.0,
      PetStage.elite => 50.0,
      PetStage.legend => 52.0,
      PetStage.mythic => 56.0,
    };

    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: VeloColors.paperWhite,
        borderRadius: VeloRadius.all,
        border: Border.all(color: accent, width: 3),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(VeloRadius.standard - 3)),
        child: Image.asset(
          petAssetPath(species, stage),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Center(
            child: Icon(
              stage == PetStage.egg ? Icons.egg_rounded : icon,
              size: size,
              color: accent,
            ),
          ),
        ),
      ),
    );
  }
}
