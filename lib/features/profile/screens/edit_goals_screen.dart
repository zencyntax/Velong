import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/velo_colors.dart';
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
      appBar: AppBar(title: const Text('Ubah Target Harian')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VeloCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Air Minum Harian',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${numFmt.format(_hydrationMl)} ml / hari',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: palette.hydrationAccent,
                          ),
                    ),
                    Slider(
                      value: _hydrationMl.toDouble(),
                      min: 1000,
                      max: 4000,
                      divisions: 12,
                      activeColor: palette.hydrationAccent,
                      onChanged: (v) =>
                          setState(() => _hydrationMl = v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              VeloCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Langkah Harian',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${numFmt.format(_stepsGoal)} langkah / hari',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: palette.stepsAccent,
                          ),
                    ),
                    Slider(
                      value: _stepsGoal.toDouble(),
                      min: 3000,
                      max: 15000,
                      divisions: 12,
                      activeColor: palette.stepsAccent,
                      onChanged: (v) => setState(() => _stepsGoal = v.round()),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _save,
                child: const Text('Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
