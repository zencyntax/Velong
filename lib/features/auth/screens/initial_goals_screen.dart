import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../providers/auth_provider.dart';

/// Matches Stitch AI `code (6).html`: Langkah 2 dari 2 preset cards for Hydration & Steps.
class InitialGoalsScreen extends ConsumerStatefulWidget {
  const InitialGoalsScreen({super.key});

  @override
  ConsumerState<InitialGoalsScreen> createState() => _InitialGoalsScreenState();
}

class _InitialGoalsScreenState extends ConsumerState<InitialGoalsScreen> {
  int _hydrationMl = 2000;
  int _stepsGoal = 8000;

  static const _hydrationPresets = [1500, 2000, 2500, 3000];
  static const _stepsPresets = [5000, 8000, 10000, 12000];

  Future<void> _save({bool useDefaults = false}) async {
    await ref.read(authProvider.notifier).completeInitialGoals(
          hydrationGoalMl: useDefaults ? 2000 : _hydrationMl,
          stepsGoal: useDefaults ? 8000 : _stepsGoal,
        );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final numFmt = NumberFormat.decimalPattern('id');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.brandContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Langkah 2 dari 2',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: palette.onBrandContainer,
                          ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _save(useDefaults: true),
                    child: Text(
                      'Lewati',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: palette.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Atur target harian Anda',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Target ini dapat disesuaikan kapan saja di halaman Profil.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: [
                    VeloCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: palette.hydrationContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  color: palette.hydrationAccent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Target Hidrasi',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Asupan air minum per hari',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${numFmt.format(_hydrationMl)} ml',
                                style: VeloTypography.tabularMetric(
                                  Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: palette.hydrationAccent,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: _hydrationPresets.map((preset) {
                              final selected = _hydrationMl == preset;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: preset == _hydrationPresets.last
                                        ? 0
                                        : 4,
                                  ),
                                  child: InkWell(
                                    onTap: () =>
                                        setState(() => _hydrationMl = preset),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? palette.hydrationContainer
                                            : palette.surfaceElevated,
                                        borderRadius: BorderRadius.circular(12),
                                        border: selected
                                            ? Border.all(
                                                color: palette.hydrationAccent,
                                              )
                                            : null,
                                      ),
                                      child: Text(
                                        numFmt.format(preset),
                                        style: VeloTypography.tabularMetric(
                                          Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: selected
                                                    ? palette.hydrationAccent
                                                    : palette.textSecondary,
                                              ),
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
                    const SizedBox(height: 14),
                    VeloCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: palette.stepsContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.directions_walk_rounded,
                                  color: palette.stepsAccent,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Target Langkah',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Langkah aktif harian',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                numFmt.format(_stepsGoal),
                                style: VeloTypography.tabularMetric(
                                  Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: palette.stepsAccent),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: _stepsPresets.map((preset) {
                              final selected = _stepsGoal == preset;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right:
                                        preset == _stepsPresets.last ? 0 : 4,
                                  ),
                                  child: InkWell(
                                    onTap: () =>
                                        setState(() => _stepsGoal = preset),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? palette.stepsContainer
                                            : palette.surfaceElevated,
                                        borderRadius: BorderRadius.circular(12),
                                        border: selected
                                            ? Border.all(
                                                color: palette.stepsAccent,
                                              )
                                            : null,
                                      ),
                                      child: Text(
                                        numFmt.format(preset),
                                        style: VeloTypography.tabularMetric(
                                          Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: selected
                                                    ? palette.stepsAccent
                                                    : palette.textSecondary,
                                              ),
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
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _save(useDefaults: false),
                child: const Text('Simpan & Mulai'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
