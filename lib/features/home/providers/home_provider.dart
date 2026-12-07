import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/daily_habit_model.dart';
import '../../../data/models/mission_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/habit_repository.dart';
import '../../auth/providers/auth_provider.dart';

class HomeState {
  const HomeState({
    required this.habit,
    required this.missions,
  });

  final DailyHabitState habit;
  final List<DailyMission> missions;

  HomeState copyWith({
    DailyHabitState? habit,
    List<DailyMission>? missions,
  }) {
    return HomeState(
      habit: habit ?? this.habit,
      missions: missions ?? this.missions,
    );
  }
}

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    final user = ref.watch(authProvider).user ??
        const UserProfile(id: 'guest', name: 'Atlet', email: '');
    final habit = ref.watch(habitRepositoryProvider).loadTodayHabit();
    final missions = ref.watch(habitRepositoryProvider).buildMissions(
          user: user,
          habit: habit,
        );
    if (user.id != 'guest') {
      Future.microtask(() => _syncFromServer(user));
    }
    return HomeState(habit: habit, missions: missions);
  }

  HabitRepository get _repo => ref.read(habitRepositoryProvider);

  Future<void> _syncFromServer(UserProfile user) async {
    final remote = await _repo.fetchTodayHabit();
    if (ref.read(authProvider).user?.id != user.id) return;
    final missions = _repo.buildMissions(user: user, habit: remote);
    state = HomeState(habit: remote, missions: missions);
  }

  Future<void> addHydration(int ml) async {
    final next = await _repo.adjustHydrationRemote(state.habit, ml);
    _updateLocalState(next);
  }

  Future<void> correctHydration(int ml) async {
    final next = await _repo.adjustHydrationRemote(state.habit, -ml);
    _updateLocalState(next);
  }

  Future<void> addSteps(int steps) async {
    final next = await _repo.adjustStepsRemote(state.habit, steps);
    _updateLocalState(next);
  }

  Future<void> recordWorkoutCompleted() async {
    final next = state.habit.copyWith(
      workoutsCompleted: state.habit.workoutsCompleted + 1,
    );
    await _repo.saveTodayHabit(next);
    _updateLocalState(next);
  }

  Future<int> claimMission(String missionId) async {
    final mission = state.missions.where((m) => m.id == missionId).firstOrNull;
    if (mission == null || !mission.isCompleted || mission.isClaimed) {
      return 0;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return 0;

    final result = await _repo.claimMission(
      user: user,
      habit: state.habit,
      mission: mission,
    );
    if (result == null) return 0;

    await ref.read(authProvider.notifier).updateUser(result.user);
    _updateLocalState(result.habit, userOverride: result.user);
    return result.coinReward;
  }

  Future<String> simulateDayRollover() async {
    final user = ref.read(authProvider).user;
    if (user == null) return 'Tidak ada sesi aktif.';

    final eval = await _repo.rolloverDay(user: user, habit: state.habit);
    await ref.read(authProvider.notifier).updateUser(eval.updatedUser);

    final resetHabit = DailyHabitState(dateKey: _repo.todayKey());
    _updateLocalState(resetHabit, userOverride: eval.updatedUser);

    if (eval.targetMet) {
      return 'Target harian terpenuhi! Streak naik menjadi ${eval.updatedUser.streakDays} hari.';
    }
    if (eval.usedFreeze) {
      return 'Tidak ada target tercapai. 1 Streak Freeze dipakai otomatis (sisa ${eval.updatedUser.streakFreezeCount}). Streak tetap ${eval.updatedUser.streakDays} hari!';
    }
    if (eval.streakReset) {
      return 'Stok Streak Freeze habis dan target tidak tercapai. Streak kembali ke 0.';
    }
    return 'Hari baru dimulai. Penuhi satu target hari ini untuk memulai streak!';
  }

  void _updateLocalState(
    DailyHabitState nextHabit, {
    UserProfile? userOverride,
  }) {
    final user = userOverride ??
        ref.read(authProvider).user ??
        const UserProfile(id: 'guest', name: 'Atlet', email: '');
    final missions = _repo.buildMissions(user: user, habit: nextHabit);
    state = HomeState(habit: nextHabit, missions: missions);
  }
}

final homeProvider =
    NotifierProvider<HomeNotifier, HomeState>(HomeNotifier.new);
