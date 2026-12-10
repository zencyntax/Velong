import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/stitch_top_bar.dart';
import '../../../core/widgets/velo_card.dart';
import '../../auth/providers/auth_provider.dart';

class EditGoalsScreen extends ConsumerStatefulWidget {
  const EditGoalsScreen({super.key});

  @override
  ConsumerState<EditGoalsScreen> createState() => _EditGoalsScreenState();
}

class _EditGoalsScreenState extends ConsumerState<EditGoalsScreen> {
  late int _hydrationMl;
  late int _stepsGoal;

  static const _hydrationPresets = [1500, 2000, 2500, 3000];
  static const _stepsPresets = [5000, 8000, 10000, 12000];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _hydrationMl = user?.hydrationGoalMl ?? 2000;
    _stepsGoal = user?.stepsGoal ?? 8000;
  }

  Future<void> _save() async {
    await ref.read(authProvider.notifier).updateDailyGoals(
          hydrationGoalMl: _hydrationMl,
          stepsGoal: _stepsGoal,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target harian berhasil diperbarui.')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final numFmt = NumberFormat.decimalPattern('id');

    return Scaffold(
      body: SafeArea(
        child: VeloResponsiveContainer(
          child: Column(
            children: [
              const StitchTopBar(title: 'Ubah Target Harian'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  children: [
                    VeloCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Target Air Minum Harian',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${numFmt.format(_hydrationMl)} ml / hari',
                            style: VeloTypography.tabularMetric(
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: palette.hydrationText,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _hydrationMl.toDouble().clamp(1000, 4000),
                            min: 1000,
                            max: 4000,
                            divisions: 12,
                            activeColor: palette.hydrationStroke,
                            onChanged: (v) =>
                                setState(() => _hydrationMl = v.round()),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _hydrationPresets.map((ml) {
                              final selected = _hydrationMl == ml;
                              return _PresetButton(
                                label: '${numFmt.format(ml)} ml',
                                selected: selected,
                                activeBg: palette.hydrationContainer,
                                activeFg: palette.hydrationText,
                                onTap: () => setState(() => _hydrationMl = ml),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    VeloCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Target Langkah Harian',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${numFmt.format(_stepsGoal)} langkah / hari',
                            style: VeloTypography.tabularMetric(
                              Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: palette.stepsText,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _stepsGoal.toDouble().clamp(3000, 15000),
                            min: 3000,
                            max: 15000,
                            divisions: 12,
                            activeColor: palette.stepsStroke,
                            onChanged: (v) =>
                                setState(() => _stepsGoal = v.round()),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _stepsPresets.map((steps) {
                              final selected = _stepsGoal == steps;
                              return _PresetButton(
                                label: numFmt.format(steps),
                                selected: selected,
                                activeBg: palette.stepsContainer,
                                activeFg: palette.stepsText,
                                onTap: () => setState(() => _stepsGoal = steps),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Pilih preset $label',
      child: Material(
        color: selected ? activeBg : palette.surfaceElevated,
        borderRadius: BorderRadius.circular(VeloTheme.radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(VeloTheme.radius),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 72),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VeloTheme.radius),
              border: Border.all(
                color: selected ? activeFg : palette.borderSubtle,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: selected ? activeFg : palette.textSecondary,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
