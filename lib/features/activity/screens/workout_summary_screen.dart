import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/velo_card.dart';
import '../../../core/widgets/velo_route_map.dart';
import '../../../data/models/activity_session_model.dart';
import '../../profile/providers/activity_history_provider.dart';

class WorkoutSummaryScreen extends ConsumerStatefulWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.draft,
    this.showMapTiles = true,
  });

  final ActivitySession draft;
  final bool showMapTiles;

  @override
  ConsumerState<WorkoutSummaryScreen> createState() =>
      _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends ConsumerState<WorkoutSummaryScreen> {
  late final TextEditingController _titleController;
  final _notesController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.draft.title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final updated = widget.draft.copyWith(
      title: _titleController.text.trim().isEmpty
          ? widget.draft.sportType.defaultTitle
          : _titleController.text.trim(),
      notes: _notesController.text.trim(),
    );

    final saved =
        await ref.read(activityHistoryProvider.notifier).saveWorkout(updated);
    if (!mounted) return;

    final isPending = saved.syncStatus == SyncStatus.pendingSync;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isPending
              ? 'Disimpan offline di perangkat. Akan otomatis tersinkron saat online.'
              : 'Aktivitas tersimpan dan dibagikan ke linimasa Squad.',
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final isOnline = ref.watch(connectivityProvider);
    final draft = widget.draft;
    final dateText = DateFormat('EEE, d MMM · HH:mm').format(draft.startedAt);

    return Scaffold(
      body: SafeArea(
        child: VeloResponsiveContainer(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.stepsContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: palette.stepsText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sesi Selesai',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          dateText,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: palette.amberContainer,
                      borderRadius: BorderRadius.circular(VeloTheme.radius),
                    ),
                    child: Text(
                      '+60 Koin',
                      style: VeloTypography.tabularMetric(
                        Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: palette.amberText,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: palette.surfaceCard,
                  borderRadius: BorderRadius.circular(VeloTheme.radius),
                  border: Border.all(color: palette.borderSubtle),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    SizedBox(
                      height: 176,
                      child: VeloRouteMap(
                        points: draft.routePoints,
                        interactive: false,
                        borderRadius: 0,
                        showTiles: widget.showMapTiles && isOnline,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: palette.borderSubtle),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryStat(
                              label: 'Jarak',
                              value:
                                  '${draft.distanceKm.toStringAsFixed(2).replaceAll('.', ',')} km',
                            ),
                          ),
                          Expanded(
                            child: _SummaryStat(
                              label: 'Durasi',
                              value: draft.formattedDuration,
                            ),
                          ),
                          Expanded(
                            child: _SummaryStat(
                              label: draft.sportType.prefersPaceMetric
                                  ? 'Pace'
                                  : 'Kecepatan',
                              value: draft.formattedPaceOrSpeed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Aktivitas',
                  hintText: 'Contoh: Lari Pagi',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _notesController,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Catatan Singkat',
                  hintText: 'Bagaimana rasanya sesi hari ini?',
                ),
              ),
              const SizedBox(height: 16),
              if (!isOnline)
                const OfflineBanner(
                  message:
                      'Offline: Aktivitas disimpan lokal dan akan otomatis tersinkron saat online.',
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.stepsContainer,
                    borderRadius: BorderRadius.circular(VeloTheme.radius),
                    border: Border.all(
                      color: palette.stepsText.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_done_rounded,
                        size: 20,
                        color: palette.stepsText,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Online: Tersimpan dan langsung dibagikan ke linimasa Squad.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: palette.textPrimary,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: VeloResponsiveContainer(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: palette.ctaForeground,
                    ),
                  )
                : const Text('Simpan Aktivitas'),
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: VeloTypography.tabularMetric(
              Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ],
    );
  }
}
