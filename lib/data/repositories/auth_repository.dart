import '../../core/network/api_client.dart';
import '../../core/storage/local_prefs.dart';
import '../mock/mock_seed_data.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Future<UserProfile?> restoreSession();
  Future<UserProfile> loginWithEmail({
    required String email,
    required String password,
  });
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  });
  Future<UserProfile> continueWithGoogle({required bool isNewAccountHint});
  Future<void> sendPasswordReset(String email);
  Future<UserProfile> updateGoals({
    required UserProfile current,
    required int hydrationGoalMl,
    required int stepsGoal,
    bool hasCompletedInitialGoals = true,
  });
  Future<void> saveUserProfile(UserProfile profile);
  Future<void> logout();
}

/// Hybrid AuthRepository: uses Node.js + PostgreSQL API when reachable,
/// with automatic local mock fallback when offline or in standalone mode.
class HybridAuthRepository implements AuthRepository {
  HybridAuthRepository(
    this._prefs,
    this._api,
  ) : _mock = MockAuthRepository(_prefs);

  final LocalPrefs _prefs;
  final ApiClient _api;
  final MockAuthRepository _mock;

  @override
  Future<UserProfile?> restoreSession() async {
    final token = _prefs.getSessionToken();
    if (token == null || token.isEmpty) return null;

    if (_api.enabled && !token.startsWith('mock_') && !token.startsWith('google_')) {
      try {
        final res = await _api.get('/api/users/me');
        final userJson = res['user'] as Map<String, dynamic>?;
        if (userJson != null) {
          final user = UserProfile.fromJson(userJson);
          await _prefs.saveUserProfile(user);
          return user;
        }
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          await _prefs.clearSession();
          return null;
        }
      } on ApiUnreachableException {
        // Fallback to locally cached user when server is unreachable.
      }
    }

    return _prefs.getUserProfile();
  }

  @override
  Future<UserProfile> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post(
        '/api/auth/login',
        authenticated: false,
        body: {
          'email': email.trim(),
          'password': password,
        },
      );
      return await _persistAuthResponse(res);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } on ApiUnreachableException {
      return _mock.loginWithEmail(email: email, password: password);
    }
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.post(
        '/api/auth/register',
        authenticated: false,
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
        },
      );
      return await _persistAuthResponse(res);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } on ApiUnreachableException {
      return _mock.register(name: name, email: email, password: password);
    }
  }

  @override
  Future<UserProfile> continueWithGoogle({
    required bool isNewAccountHint,
  }) async {
    try {
      final res = await _api.post(
        '/api/auth/google',
        authenticated: false,
        body: {'isNewAccountHint': isNewAccountHint},
      );
      return await _persistAuthResponse(res);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } on ApiUnreachableException {
      return _mock.continueWithGoogle(isNewAccountHint: isNewAccountHint);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _api.post(
        '/api/auth/forgot-password',
        authenticated: false,
        body: {'email': email.trim()},
      );
    } on ApiException catch (e) {
      throw AuthException(e.message);
    } on ApiUnreachableException {
      await _mock.sendPasswordReset(email);
    }
  }

  @override
  Future<UserProfile> updateGoals({
    required UserProfile current,
    required int hydrationGoalMl,
    required int stepsGoal,
    bool hasCompletedInitialGoals = true,
  }) async {
    try {
      final res = await _api.patch(
        '/api/users/me/goals',
        body: {
          'hydrationGoalMl': hydrationGoalMl,
          'stepsGoal': stepsGoal,
          'hasCompletedInitialGoals': hasCompletedInitialGoals,
        },
      );
      final user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
      await _prefs.saveUserProfile(user);
      return user;
    } on ApiUnreachableException {
      return _mock.updateGoals(
        current: current,
        hydrationGoalMl: hydrationGoalMl,
        stepsGoal: stepsGoal,
        hasCompletedInitialGoals: hasCompletedInitialGoals,
      );
    }
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) =>
      _mock.saveUserProfile(profile);

  @override
  Future<void> logout() => _prefs.clearSession();

  Future<UserProfile> _persistAuthResponse(Map<String, dynamic> res) async {
    final token = res['token'] as String;
    final user = UserProfile.fromJson(res['user'] as Map<String, dynamic>);
    await _prefs.saveSessionToken(token);
    await _prefs.saveUserProfile(user);
    return user;
  }
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._prefs);

  final LocalPrefs _prefs;
  final Map<String, ({String password, UserProfile profile})> _accounts = {
    MockSeedData.demoEmail: (
      password: MockSeedData.demoPassword,
      profile: MockSeedData.demoUser,
    ),
    MockSeedData.demoEmailAlt: (
      password: MockSeedData.demoPassword,
      profile: MockSeedData.demoUser,
    ),
  };

  @override
  Future<UserProfile?> restoreSession() async {
    final token = _prefs.getSessionToken();
    if (token == null || token.isEmpty) return null;
    return _prefs.getUserProfile();
  }

  @override
  Future<UserProfile> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalized = email.trim().toLowerCase();
    final record = _accounts[normalized];
    if (record == null) {
      throw const AuthException(
        'Email tidak ditemukan. Coba raka.pratama@velo.id atau daftar akun baru.',
      );
    }
    if (record.password != password) {
      throw const AuthException('Kata sandi salah. Silakan periksa kembali.');
    }

    await _prefs.saveSessionToken('mock_token_${record.profile.id}');
    await _prefs.saveUserProfile(record.profile);
    return record.profile;
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      throw const AuthException('Email sudah terdaftar. Silakan masuk.');
    }

    final profile = UserProfile(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
      hydrationGoalMl: 2000,
      stepsGoal: 8000,
      streakDays: 0,
      coins: 50,
      streakFreezeCount: 1,
      hasCompletedInitialGoals: false,
    );
    _accounts[normalized] = (password: password, profile: profile);
    await _prefs.saveSessionToken('mock_token_${profile.id}');
    await _prefs.saveUserProfile(profile);
    return profile;
  }

  @override
  Future<UserProfile> continueWithGoogle({
    required bool isNewAccountHint,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final profile = isNewAccountHint
        ? UserProfile(
            id: 'google-${DateTime.now().millisecondsSinceEpoch}',
            name: 'Atlet Velo',
            email: 'atlet.google@velo.app',
            hydrationGoalMl: 2000,
            stepsGoal: 8000,
            streakDays: 0,
            coins: 50,
            streakFreezeCount: 1,
            hasCompletedInitialGoals: false,
          )
        : MockSeedData.demoUser;

    await _prefs.saveSessionToken('google_token_${profile.id}');
    await _prefs.saveUserProfile(profile);
    return profile;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = email.trim().toLowerCase();
    if (!normalized.contains('@') || !normalized.contains('.')) {
      throw const AuthException('Masukkan alamat email yang valid.');
    }
  }

  @override
  Future<UserProfile> updateGoals({
    required UserProfile current,
    required int hydrationGoalMl,
    required int stepsGoal,
    bool hasCompletedInitialGoals = true,
  }) async {
    final updated = current.copyWith(
      hydrationGoalMl: hydrationGoalMl,
      stepsGoal: stepsGoal,
      hasCompletedInitialGoals: hasCompletedInitialGoals,
    );
    await saveUserProfile(updated);
    return updated;
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    final existing = _accounts[profile.email.toLowerCase()];
    if (existing != null) {
      _accounts[profile.email.toLowerCase()] = (
        password: existing.password,
        profile: profile,
      );
    }
    await _prefs.saveUserProfile(profile);
  }

  @override
  Future<void> logout() async {
    await _prefs.clearSession();
  }
}
