import 'package:flutter/material.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../data/models/user_model.dart';

class StreakEvolutionDialog extends StatefulWidget {
  const StreakEvolutionDialog({
    super.key,
    required this.user,
  });

  final UserProfile user;

  @override
  State<StreakEvolutionDialog> createState() => _StreakEvolutionDialogState();
}

class _StreakEvolutionDialogState extends State<StreakEvolutionDialog> {
  static const _milestones = <int, _MilestoneInfo>{
    3: _MilestoneInfo(
      badge: 'Milestone Hari ke-3',
      tierTransition: 'Ember ke Spark (Level 1)',
      coins: '+50 Koin',
      desc: 'Awal yang kuat. Api streak Anda menyala untuk pertama kalinya.',
    ),
    10: _MilestoneInfo(
      badge: 'Milestone Hari ke-10',
      tierTransition: 'Spark ke Blaze (Level 2)',
      coins: '+100 Koin',
      desc: 'Konsistensi 10 hari beruntun. Tingkat api streak Anda naik ke Blaze.',
    ),
    50: _MilestoneInfo(
      badge: 'Milestone Hari ke-50',
      tierTransition: 'Blaze ke Inferno (Level 3)',
      coins: '+200 Koin',
      desc: '50 hari tanpa putus dengan konsistensi target harian.',
    ),
    100: _MilestoneInfo(
      badge: 'Milestone Hari ke-100',
      tierTransition: 'Inferno ke Nova (Level 4)',
      coins: '+350 Koin',
      desc: '100 hari beruntun menandai kebiasaan aktif jangka panjang.',
    ),
    200: _MilestoneInfo(
      badge: 'Milestone Hari ke-200',
      tierTransition: 'Nova ke Zenith (Level 5)',
      coins: '+500 Koin',
      desc: '200 hari konsisten menjaga hidrasi, langkah, dan olahraga.',
    ),
    300: _MilestoneInfo(
      badge: 'Milestone Hari ke-300',
      tierTransition: 'Zenith ke Velo Legend',
      coins: '+1.000 Koin',
      desc: '300 hari konsisten mencapai kasta tertinggi Velo Legend.',
    ),
  };

  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final days = widget.user.streakDays;
    if (days >= 300) {
      _selectedDay = 300;
    } else if (days >= 200) {
      _selectedDay = 200;
    } else if (days >= 100) {
      _selectedDay = 100;
    } else if (days >= 50) {
      _selectedDay = 50;
    } else if (days >= 10) {
      _selectedDay = 10;
    } else {
      _selectedDay = 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final info = _milestones[_selectedDay]!;

    return Dialog(
      backgroundColor: palette.surfaceCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VeloTheme.radius),
        side: BorderSide(color: palette.borderSubtle),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      info.badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: palette.amberText,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Tutup dialog',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: palette.brandAccentContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: 38,
                  color: palette.brandAccent,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Evolusi Api Streak',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Text(
                  info.tierTransition,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: palette.textPrimary,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                info.desc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: palette.hydrationContainer,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.ac_unit_rounded,
                      size: 16,
                      color: palette.hydrationText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Stok Streak Freeze: ${widget.user.streakFreezeCount}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.hydrationText,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Jalur Evolusi Api',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          info.coins,
                          style: VeloTypography.tabularMetric(
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: palette.amberText,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: _milestones.keys.map((day) {
                        final active = _selectedDay == day;
                        final reached = widget.user.streakDays >= day;
                        return Semantics(
                          button: true,
                          selected: active,
                          label: 'Milestone hari ke $day',
                          child: InkWell(
                            onTap: () => setState(() => _selectedDay = day),
                            borderRadius: BorderRadius.circular(
                              VeloTheme.radius,
                            ),
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 52,
                                minHeight: 44,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? palette.ctaBackground
                                    : (reached
                                        ? palette.amberContainer
                                        : palette.surfaceCard),
                                borderRadius: BorderRadius.circular(
                                  VeloTheme.radius,
                                ),
                                border: Border.all(
                                  color: active
                                      ? palette.ctaBackground
                                      : palette.borderSubtle,
                                ),
                              ),
                              child: Text(
                                '$day',
                                style: VeloTypography.tabularMetric(
                                  Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: active
                                            ? palette.ctaForeground
                                            : (reached
                                                ? palette.amberText
                                                : palette.textSecondary),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Keren, Lanjutkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MilestoneInfo {
  const _MilestoneInfo({
    required this.badge,
    required this.tierTransition,
    required this.coins,
    required this.desc,
  });

  final String badge;
  final String tierTransition;
  final String coins;
  final String desc;
}
