import 'package:flutter/material.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../data/models/mission_model.dart';

class DailyMissionsList extends StatelessWidget {
  const DailyMissionsList({
    super.key,
    required this.missions,
    required this.onClaim,
    required this.onStartWorkout,
  });

  final List<DailyMission> missions;
  final ValueChanged<DailyMission> onClaim;
  final VoidCallback onStartWorkout;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Misi Harian',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Hadiah Koin',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: palette.surfaceCard,
            borderRadius: BorderRadius.circular(VeloTheme.radius),
            border: Border.all(color: palette.borderSubtle),
          ),
          child: Column(
            children: List.generate(missions.length, (index) {
              final mission = missions[index];
              final isLast = index == missions.length - 1;
              final isReady = mission.isCompleted && !mission.isClaimed;
              final dotColor = switch (mission.type) {
                MissionType.hydration => palette.hydrationStroke,
                MissionType.steps => palette.stepsStroke,
                MissionType.workout => palette.brandAccent,
              };

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(color: palette.surfaceElevated),
                        ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mission.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isReady
                                ? '+${mission.coinReward} Koin siap diklaim'
                                : mission.isClaimed
                                    ? 'Selesai (+${mission.coinReward} Koin)'
                                    : '${mission.currentValue} / ${mission.targetValue} ${mission.unitLabel} (+${mission.coinReward} Koin)',
                            style: VeloTypography.tabularMetric(
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isReady
                                        ? palette.amberText
                                        : palette.textSecondary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (mission.isClaimed)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: palette.stepsText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Diklaim',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: palette.stepsText),
                          ),
                        ],
                      )
                    else if (mission.isCompleted)
                      FilledButton(
                        onPressed: () => onClaim(mission),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(76, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          backgroundColor: palette.stepsText,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Klaim'),
                      )
                    else if (mission.type == MissionType.workout)
                      FilledButton(
                        onPressed: onStartWorkout,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(76, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: const Text('Mulai'),
                      )
                    else
                      Text(
                        'Aktif',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
