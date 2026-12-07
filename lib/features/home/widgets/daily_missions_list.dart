import 'package:flutter/material.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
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
            Text(
              'Misi Harian',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              'Hadiah Koin',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...missions.map((mission) {
          final isReady = mission.isCompleted && !mission.isClaimed;
          final icon = switch (mission.type) {
            MissionType.hydration => Icons.water_drop_rounded,
            MissionType.steps => Icons.directions_walk_rounded,
            MissionType.workout => Icons.directions_run_rounded,
          };

          final iconBg = mission.isCompleted
              ? palette.dustyPurpleSoft
              : palette.brandContainer;
          final iconFg = mission.isCompleted
              ? palette.dustyPurpleLight
              : palette.coinGold;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: VeloCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      mission.isCompleted ? Icons.check_circle_rounded : icon,
                      color: iconFg,
                      size: 20,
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
                                  ? 'Selesai · +${mission.coinReward} Koin diterima'
                                  : '${mission.currentValue} / ${mission.targetValue} ${mission.unitLabel} · +${mission.coinReward} Koin',
                          style: VeloTypography.tabularMetric(
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isReady
                                      ? palette.coinGold
                                      : palette.textSecondary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (mission.isClaimed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Diklaim',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    )
                  else if (mission.isCompleted)
                    InkWell(
                      onTap: () => onClaim(mission),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: palette.dustyPurple,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Klaim',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    )
                  else if (mission.type == MissionType.workout)
                    InkWell(
                      onTap: onStartWorkout,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brandPrimary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Mulai',
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: palette.onBrandPrimary),
                        ),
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
