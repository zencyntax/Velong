import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity_service.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/activity_session_model.dart';
import '../../../data/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/providers/home_provider.dart';
import '../../squad/providers/squad_provider.dart';

class ActivityHistoryState {
  const ActivityHistoryState({
    this.sessions = const [],
    this.selectedFilter,
    this.isLoading = false,
  });

  final List<ActivitySession> sessions;
  final SportType? selectedFilter;
  final bool isLoading;

  List<ActivitySession> get filteredSessions {
    if (selectedFilter == null) return sessions;
    return sessions.where((s) => s.sportType == selectedFilter).toList();
  }

  int get pendingSyncCount =>
      sessions.where((s) => s.syncStatus == SyncStatus.pendingSync).length;

  ActivityHistoryState copyWith({
    List<ActivitySession>? sessions,
    SportType? selectedFilter,
    bool clearFilter = false,
    bool? isLoading,
  }) {
    return ActivityHistoryState(
      sessions: sessions ?? this.sessions,
      selectedFilter:
          clearFilter ? null : (selectedFilter ?? this.selectedFilter),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ActivityHistoryNotifier extends Notifier<ActivityHistoryState> {
  Future<void>? _loadFuture;

  @override
  ActivityHistoryState build() {
    final user = ref.watch(authProvider).user;
    if (user != null) {
      _loadFuture = Future.microtask(() => load(user));
    }
    return const ActivityHistoryState(isLoading: true);
  }

  Future<void> load(UserProfile user) async {
    final isOnline = ref.read(connectivityProvider);
    final list = await ref
        .read(activityRepositoryProvider)
        .loadActivities(currentUser: user, isOnline: isOnline);
    state = state.copyWith(sessions: list, isLoading: false);
  }

  void setFilter(SportType? sport) {
    if (sport == null) {
      state = state.copyWith(clearFilter: true);
    } else {
      state = state.copyWith(selectedFilter: sport);
    }
  }

  Future<ActivitySession> saveWorkout(ActivitySession draft) async {
    if (_loadFuture != null) {
      await _loadFuture;
    }
    final isOnline = ref.read(connectivityProvider);
    final initial = draft.copyWith(
      syncStatus: isOnline ? SyncStatus.synced : SyncStatus.pendingSync,
    );

    final saved = await ref
        .read(activityRepositoryProvider)
        .saveActivity(initial, isOnline: isOnline);
    await ref.read(homeProvider.notifier).recordWorkoutCompleted();

    if (saved.syncStatus == SyncStatus.synced) {
      await ref.read(squadProvider.notifier).publishWorkout(saved);
    }

    state = state.copyWith(
      sessions: [saved, ...state.sessions],
    );
    return saved;
  }

  Future<int> syncPendingNow() async {
    if (_loadFuture != null) {
      await _loadFuture;
    }
    final pending = state.sessions
        .where((s) => s.syncStatus == SyncStatus.pendingSync)
        .toList();
    if (pending.isEmpty) return 0;

    final updatedCount =
        await ref.read(activityRepositoryProvider).syncPendingActivities();
    if (updatedCount == 0) return 0;

    for (final session in pending) {
      await ref.read(squadProvider.notifier).publishWorkout(
            session.copyWith(syncStatus: SyncStatus.synced),
          );
    }
    state = state.copyWith(
      sessions: state.sessions
          .map((s) => s.syncStatus == SyncStatus.pendingSync
              ? s.copyWith(syncStatus: SyncStatus.synced)
              : s)
          .toList(),
    );
    return updatedCount;
  }

  ActivitySession? findById(String id) {
    return state.sessions.where((s) => s.id == id).firstOrNull;
  }
}

final activityHistoryProvider =
    NotifierProvider<ActivityHistoryNotifier, ActivityHistoryState>(
  ActivityHistoryNotifier.new,
);
