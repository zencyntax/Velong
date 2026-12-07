import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.sessionExpiredNotice = false,
  });

  final AuthStatus status;
  final UserProfile? user;
  final bool isLoading;
  final String? errorMessage;
  final bool sessionExpiredNotice;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? sessionExpiredNotice,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sessionExpiredNotice: sessionExpiredNotice ?? this.sessionExpiredNotice,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.read(apiClientProvider).onSessionExpired = () {
      if (state.isAuthenticated) {
        expireSession();
      }
    };
    return const AuthState();
  }

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> initializeSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final restored = await _repo.restoreSession();
    if (restored != null) {
      state = AuthState(
        status: AuthStatus.authenticated,
        user: restored,
      );
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repo.loginWithEmail(
        email: email,
        password: password,
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        user: profile,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await _repo.register(
        name: name,
        email: email,
        password: password,
      );
      state = AuthState(
        status: AuthStatus.authenticated,
        user: profile,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> continueWithGoogle({bool isNewAccountHint = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final profile =
        await _repo.continueWithGoogle(isNewAccountHint: isNewAccountHint);
    state = AuthState(
      status: AuthStatus.authenticated,
      user: profile,
    );
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repo.sendPasswordReset(email);
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> completeInitialGoals({
    required int hydrationGoalMl,
    required int stepsGoal,
  }) async {
    final current = state.user;
    if (current == null) return;
    final updated = await _repo.updateGoals(
      current: current,
      hydrationGoalMl: hydrationGoalMl,
      stepsGoal: stepsGoal,
      hasCompletedInitialGoals: true,
    );
    state = state.copyWith(user: updated);
  }

  Future<void> updateUser(UserProfile updated) async {
    await _repo.saveUserProfile(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> updateDailyGoals({
    required int hydrationGoalMl,
    required int stepsGoal,
  }) async {
    final current = state.user;
    if (current == null) return;
    final updated = await _repo.updateGoals(
      current: current,
      hydrationGoalMl: hydrationGoalMl,
      stepsGoal: stepsGoal,
      hasCompletedInitialGoals: current.hasCompletedInitialGoals,
    );
    state = state.copyWith(user: updated);
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void clearExpiredNotice() {
    if (state.sessionExpiredNotice) {
      state = state.copyWith(sessionExpiredNotice: false);
    }
  }

  /// Triggered when the session token expires mid-session.
  Future<void> expireSession() async {
    await _repo.logout();
    state = const AuthState(
      status: AuthStatus.expired,
      sessionExpiredNotice: true,
    );
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
