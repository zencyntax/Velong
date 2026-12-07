class DailyHabitState {
  const DailyHabitState({
    required this.dateKey,
    this.hydrationMl = 0,
    this.stepsCount = 0,
    this.workoutsCompleted = 0,
    this.claimedMissionIds = const [],
  });

  final String dateKey;
  final int hydrationMl;
  final int stepsCount;
  final int workoutsCompleted;
  final List<String> claimedMissionIds;

  DailyHabitState copyWith({
    String? dateKey,
    int? hydrationMl,
    int? stepsCount,
    int? workoutsCompleted,
    List<String>? claimedMissionIds,
  }) {
    return DailyHabitState(
      dateKey: dateKey ?? this.dateKey,
      hydrationMl: hydrationMl ?? this.hydrationMl,
      stepsCount: stepsCount ?? this.stepsCount,
      workoutsCompleted: workoutsCompleted ?? this.workoutsCompleted,
      claimedMissionIds: claimedMissionIds ?? this.claimedMissionIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'hydrationMl': hydrationMl,
        'stepsCount': stepsCount,
        'workoutsCompleted': workoutsCompleted,
        'claimedMissionIds': claimedMissionIds,
      };

  factory DailyHabitState.fromJson(Map<String, dynamic> json) =>
      DailyHabitState(
        dateKey: json['dateKey'] as String,
        hydrationMl: (json['hydrationMl'] as num?)?.toInt() ?? 0,
        stepsCount: (json['stepsCount'] as num?)?.toInt() ?? 0,
        workoutsCompleted: (json['workoutsCompleted'] as num?)?.toInt() ?? 0,
        claimedMissionIds: (json['claimedMissionIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );
}
