enum MissionType {
  hydration,
  steps,
  workout,
}

class DailyMission {
  const DailyMission({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.targetValue,
    required this.currentValue,
    required this.unitLabel,
    required this.coinReward,
    required this.isClaimed,
  });

  final String id;
  final String title;
  final String subtitle;
  final MissionType type;
  final int targetValue;
  final int currentValue;
  final String unitLabel;
  final int coinReward;
  final bool isClaimed;

  bool get isCompleted => currentValue >= targetValue;

  double get progress =>
      targetValue <= 0 ? 0 : (currentValue / targetValue).clamp(0.0, 1.0);
}
