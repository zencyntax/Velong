import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/activity_session_model.dart';
import '../../../data/models/squad_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/squad_repository.dart';
import '../../auth/providers/auth_provider.dart';

class SquadState {
  const SquadState({
    this.squad,
    this.errorMessage,
    this.isLoading = false,
  });

  final Squad? squad;
  final String? errorMessage;
  final bool isLoading;

  SquadState copyWith({
    Squad? squad,
    bool clearSquad = false,
    String? errorMessage,
    bool clearError = false,
    bool? isLoading,
  }) {
    return SquadState(
      squad: clearSquad ? null : (squad ?? this.squad),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SquadNotifier extends Notifier<SquadState> {
  @override
  SquadState build() {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SquadState();
    final saved = ref.read(squadRepositoryProvider).loadSavedSquad(user);
    Future.microtask(() => _syncFromServer(user));
    return SquadState(squad: saved);
  }

  SquadRepository get _repo => ref.read(squadRepositoryProvider);

  Future<void> _syncFromServer(UserProfile user) async {
    final remote = await _repo.fetchSquad(user);
    if (ref.read(authProvider).user?.id != user.id) return;
    state = state.copyWith(squad: remote, clearSquad: remote == null);
  }

  Future<bool> createSquad(String name) async {
    final user = ref.read(authProvider).user;
    if (user == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final created = await _repo.createSquad(name: name, user: user);
      await ref
          .read(authProvider.notifier)
          .updateUser(user.copyWith(squadId: created.id));
      state = SquadState(squad: created);
      return true;
    } on SquadException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<bool> joinSquad(String code) async {
    final user = ref.read(authProvider).user;
    if (user == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final joined = await _repo.joinByCode(inviteCode: code, user: user);
      await ref
          .read(authProvider.notifier)
          .updateUser(user.copyWith(squadId: joined.id));
      state = SquadState(squad: joined);
      return true;
    } on SquadException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> leaveSquad() async {
    final user = ref.read(authProvider).user;
    await _repo.leaveSquadRemote();
    if (user != null) {
      await ref
          .read(authProvider.notifier)
          .updateUser(user.copyWith(clearSquadId: true));
    }
    state = const SquadState();
  }

  Future<void> publishWorkout(ActivitySession session) async {
    final current = state.squad;
    if (current == null) return;
    final updated =
        await _repo.publishActivityToSquad(squad: current, session: session);
    state = state.copyWith(squad: updated);
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final squadProvider =
    NotifierProvider<SquadNotifier, SquadState>(SquadNotifier.new);
