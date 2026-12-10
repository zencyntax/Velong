import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/utils/format.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../readiness/domain/readiness_engine.dart';
import '../domain/hydration_model.dart';

class DailySummaryState {
  const DailySummaryState({
    required this.day,
    required this.hydration,
    required this.dehydrationStatus,
    required this.readiness,
    required this.trainingDone,
    required this.recoveryDone,
    required this.streakQualified,
    required this.consistencyPoints,
  });

  final HydrationDay hydration;
  final DateTime day;
  final DehydrationStatus dehydrationStatus;
  final ReadinessResult readiness;
  final bool trainingDone;
  final bool recoveryDone;
  final bool streakQualified;
  final int consistencyPoints;
}

final dailySummaryProvider = FutureProvider<DailySummaryState>((ref) async {
  final profile = await ref.watch(profileProvider.future);
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  final now = DateTime.now();
  final today = VeloCalendar.today(now);
  final yesterday = today.subtract(const Duration(days: 1));
  final baseMl = profile?.dailyWaterBaseMl ?? 2000;

  if (user == null) {
    final h = HydrationDay(baseTargetMl: baseMl, sweatDebtMl: 0, consumedMl: 0);
    return DailySummaryState(
      day: today,
      hydration: h,
      dehydrationStatus: h.statusAt(now),
      readiness: computeReadiness(const ReadinessInput(
        yesterdayLoad: 0,
        todayStatus: DehydrationStatus.optimal,
        yesterdayHydrationRatio: 1.0,
      )),
      trainingDone: false,
      recoveryDone: false,
      streakQualified: false,
      consistencyPoints: 0,
    );
  }

  final rows = await client
      .from('daily_states')
      .select()
      .eq('user_id', user.id)
      .inFilter('day', [VeloFormat.dayKey(today), VeloFormat.dayKey(yesterday)]);

  Map<String, dynamic>? todayRow;
  Map<String, dynamic>? yesterdayRow;
  for (final r in rows) {
    if (r['day'] == VeloFormat.dayKey(today)) todayRow = r;
    if (r['day'] == VeloFormat.dayKey(yesterday)) yesterdayRow = r;
  }

  final sweatDebt = (todayRow?['sweat_debt_ml'] as num?)?.toInt() ?? 0;
  final consumed = (todayRow?['water_consumed_ml'] as num?)?.toInt() ?? 0;
  final h = HydrationDay(baseTargetMl: baseMl, sweatDebtMl: sweatDebt, consumedMl: consumed);
  final status = h.statusAt(now);

  final yTarget = (yesterdayRow?['water_target_ml'] as num?)?.toInt() ?? baseMl;
  final yConsumed = (yesterdayRow?['water_consumed_ml'] as num?)?.toInt() ?? yTarget;
  final yLoad = (yesterdayRow?['workout_load'] as num?)?.toDouble() ?? 0;
  final readiness = computeReadiness(ReadinessInput(
    yesterdayLoad: yLoad,
    todayStatus: status,
    yesterdayHydrationRatio: yTarget > 0 ? yConsumed / yTarget : 1.0,
  ));

  return DailySummaryState(
    day: today,
    hydration: h,
    dehydrationStatus: status,
    readiness: readiness,
    trainingDone: (todayRow?['training_done'] as bool?) ?? false,
    recoveryDone: (todayRow?['recovery_done'] as bool?) ?? false,
    streakQualified: (todayRow?['streak_qualified'] as bool?) ?? false,
    consistencyPoints: (todayRow?['consistency_points'] as num?)?.toInt() ?? 0,
  );
});

class HydrationController {
  HydrationController(this._ref);
  final Ref _ref;

  Future<void> logDrink({
    required int volumeMl,
    String drinkType = 'water',
    String source = 'manual',
  }) async {
    final client = _ref.read(supabaseClientProvider);
    final sync = _ref.read(syncServiceProvider);
    final params = {
      'p_day': SyncService.todayKey(),
      'p_volume_ml': volumeMl,
      'p_drink_type': drinkType,
      'p_source': source,
    };

    try {
      await client.rpc('log_hydration_and_evaluate', params: params);
    } catch (_) {
      await sync.queueHydration(params);
    }
    _ref.invalidate(dailySummaryProvider);
    _ref.invalidate(profileProvider);
  }
}

final hydrationControllerProvider = Provider<HydrationController>((ref) {
  return HydrationController(ref);
});
