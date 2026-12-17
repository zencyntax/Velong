import '../../hydration/domain/hydration_model.dart';

enum PetMood {
  thriving('thriving', 'Bersemangat'),
  active('active', 'Habis olahraga'),
  thirsty('thirsty', 'Haus'),
  sleepy('sleepy', 'Mengantuk'),
  exhausted('exhausted', 'Kelelahan');

  const PetMood(this.code, this.label);
  final String code;
  final String label;
}

/// Evolution follows the best streak ever reached, not the current one, so
/// a broken streak costs the pet its mood for a while but never its growth.
enum PetStage {
  egg(0, 'Telur'),
  baby(1, 'Bayi'),
  junior(7, 'Remaja'),
  adult(30, 'Dewasa'),
  elite(50, 'Elit'),
  legend(100, 'Legenda'),
  mythic(300, 'Abadi');

  const PetStage(this.minStreak, this.label);
  final int minStreak;
  final String label;

  static PetStage forBestStreak(int best) {
    var stage = PetStage.egg;
    for (final s in PetStage.values) {
      if (best >= s.minStreak) stage = s;
    }
    return stage;
  }

  PetStage? get next {
    final i = PetStage.values.indexOf(this);
    return i + 1 < PetStage.values.length ? PetStage.values[i + 1] : null;
  }
}

enum PetSpecies {
  tirta('tirta', 'Tirta', 'Tetes air yang suka berlari'),
  lumo('lumo', 'Lumo', 'Tunas daun yang tumbuh saat kamu bergerak'),
  koral('koral', 'Koral', 'Si bulat yang betah bersepeda');

  const PetSpecies(this.code, this.label, this.blurb);
  final String code;
  final String label;
  final String blurb;

  static PetSpecies fromCode(String? code) =>
      PetSpecies.values.firstWhere((s) => s.code == code, orElse: () => PetSpecies.tirta);
}

String petAssetPath(PetSpecies species, PetStage stage) =>
    'assets/images/pets/${species.code}_${stage.name}.png';

String petAssetFallbackPath(PetSpecies species, PetStage stage) =>
    'assets/images/pets/${species.code}_${stage.name}.jpeg';

class PetInput {
  const PetInput({
    required this.hydrationRatio,
    required this.status,
    required this.readinessScore,
    required this.workoutDoneToday,
    required this.recoveryDoneToday,
    required this.now,
  });

  final double hydrationRatio;
  final DehydrationStatus status;
  final int readinessScore;
  final bool workoutDoneToday;
  final bool recoveryDoneToday;
  final DateTime now;
}

/// Mood priority: exhaustion and thirst are surfaced first because they ask
/// for action; "thriving" is the reward state when water and movement are
/// both done.
PetMood computePetMood(PetInput i) {
  if (i.readinessScore < 30 && i.status != DehydrationStatus.optimal) {
    return PetMood.exhausted;
  }
  if (i.status == DehydrationStatus.dehydrated) return PetMood.thirsty;
  final moved = i.workoutDoneToday || i.recoveryDoneToday;
  if (moved && i.hydrationRatio >= 0.8) return PetMood.thriving;
  if (i.workoutDoneToday) return PetMood.active;
  if (i.status == DehydrationStatus.mildlyThirsty) return PetMood.thirsty;
  if (i.now.hour >= 22 || i.now.hour < 6) return PetMood.sleepy;
  if (i.hydrationRatio >= 0.8) return PetMood.thriving;
  return PetMood.active;
}

/// One line the pet "says" on Home. Specific about the next action.
String petLine(PetMood mood, {required int remainingMl}) => switch (mood) {
      PetMood.thriving => 'Air cukup, badan gerak. Aku lagi senang-senangnya.',
      PetMood.active => remainingMl > 0
          ? 'Keringatmu tadi banyak. Masih kurang $remainingMl ml buat pulih.'
          : 'Habis olahraga dan cairan sudah balik. Mantap.',
      PetMood.thirsty => 'Aku mulai layu. Segelas air dulu, ya?',
      PetMood.sleepy => 'Sudah malam. Besok kita jalan lagi.',
      PetMood.exhausted => 'Kita kelelahan. Hari ini pemulihan saja: minum dan jalan santai.',
    };
