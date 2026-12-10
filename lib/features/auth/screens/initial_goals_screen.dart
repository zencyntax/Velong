import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/velo_card.dart';
import '../providers/auth_provider.dart';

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
        child: VeloResponsiveContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brandAccentContainer,
                          borderRadius: BorderRadius.circular(VeloTheme.radius),
                        ),
                        child: Text(
                          'Langkah 2 dari 2',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: palette.textPrimary,
                                  ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _save(useDefaults: true),
                      child: const Text('Lewati'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Atur target harian Anda',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Target ini dapat disesuaikan kapan saja di halaman Profil.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      _GoalPresetCard(
                        icon: Icons.water_drop_rounded,
                        iconColor: palette.hydrationText,
                        iconBg: palette.hydrationContainer,
                        title: 'Target Hidrasi',
                        subtitle: 'Asupan air minum per hari',
                        valueText: '${numFmt.format(_hydrationMl)} ml',
                        presets: _hydrationPresets,
                        selectedValue: _hydrationMl,
                        formatLabel: (v) => numFmt.format(v),
                        onSelect: (v) => setState(() => _hydrationMl = v),
                      ),
                      const SizedBox(height: 14),
                      _GoalPresetCard(
                        icon: Icons.directions_walk_rounded,
                        iconColor: palette.stepsText,
                        iconBg: palette.stepsContainer,
                        title: 'Target Langkah',
                        subtitle: 'Langkah aktif harian',
                        valueText: numFmt.format(_stepsGoal),
                        presets: _stepsPresets,
                        selectedValue: _stepsGoal,
                        formatLabel: (v) => numFmt.format(v),
                        onSelect: (v) => setState(() => _stepsGoal = v),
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
      ),
    );
  }
}

class _GoalPresetCard extends StatelessWidget {
  const _GoalPresetCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.presets,
    required this.selectedValue,
    required this.formatLabel,
    required this.onSelect,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String valueText;
  final List<int> presets;
  final int selectedValue;
  final String Function(int) formatLabel;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return VeloCard(
      backgroundColor: palette.surfaceElevated,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                valueText,
                style: VeloTypography.tabularMetric(
                  Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: iconColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((preset) {
              final selected = selectedValue == preset;
              return Semantics(
                button: true,
                selected: selected,
                label: '$title ${formatLabel(preset)}',
                child: InkWell(
                  onTap: () => onSelect(preset),
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 68,
                      minHeight: 44,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? iconBg : palette.surfaceCard,
                      borderRadius: BorderRadius.circular(VeloTheme.radius),
                      border: Border.all(
                        color: selected ? iconColor : palette.borderSubtle,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      formatLabel(preset),
                      textAlign: TextAlign.center,
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                              color:
                                  selected ? iconColor : palette.textSecondary,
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
    );
  }
}
