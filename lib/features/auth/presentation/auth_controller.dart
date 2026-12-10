import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/sync_service.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.weightKg,
    required this.dailyWaterBaseMl,
    required this.xpTotal,
    required this.coins,
    required this.currentStreak,
    required this.longestStreak,
    required this.streakShields,
    required this.activeLeagueTier,
    required this.onboardingDone,
    this.avatarUrl,
    this.lastQualifiedDate,
  });

  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final double weightKg;
  final int dailyWaterBaseMl;
  final int xpTotal;
  final int coins;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastQualifiedDate;
  final int streakShields;
  final String activeLeagueTier;
  final bool onboardingDone;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        username: (j['username'] as String?) ?? 'velo_user',
        displayName: (j['display_name'] as String?) ?? 'Pengguna Velo',
        avatarUrl: j['avatar_url'] as String?,
        weightKg: (j['weight_kg'] as num?)?.toDouble() ?? 65.0,
        dailyWaterBaseMl: (j['daily_water_base_ml'] as num?)?.toInt() ?? 2000,
        xpTotal: (j['xp_total'] as num?)?.toInt() ?? 0,
        coins: (j['coins'] as num?)?.toInt() ?? 100,
        currentStreak: (j['current_streak'] as num?)?.toInt() ?? 0,
        longestStreak: (j['longest_streak'] as num?)?.toInt() ?? 0,
        lastQualifiedDate: j['last_qualified_date'] != null
            ? DateTime.tryParse(j['last_qualified_date'] as String)
            : null,
        streakShields: (j['streak_shields'] as num?)?.toInt() ?? 1,
        activeLeagueTier: (j['active_league_tier'] as String?) ?? 'bronze',
        onboardingDone: (j['onboarding_done'] as bool?) ?? false,
      );
}

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

final profileProvider = FutureProvider<UserProfile?>((ref) async {
  ref.watch(authStateProvider);
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) return null;
  final res = await client.from('profiles').select().eq('id', user.id).maybeSingle();
  if (res == null) return null;
  return UserProfile.fromJson(res);
});

class AuthController {
  AuthController(this._client);
  final SupabaseClient _client;

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String username,
    required String displayName,
  }) async {
    final res = await _client.auth.signUp(email: email.trim(), password: password);
    final user = res.user;
    if (user == null) throw Exception('Registrasi gagal dibuat.');
    await _client.from('profiles').upsert({
      'id': user.id,
      'username': username.trim().toLowerCase(),
      'display_name': displayName.trim(),
      'onboarding_done': false,
    });
  }

  Future<void> completeOnboarding({
    required double weightKg,
    required int dailyWaterBaseMl,
    required String petName,
    required String petSpecies,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Belum login.');
    await _client.from('profiles').update({
      'weight_kg': weightKg,
      'daily_water_base_ml': dailyWaterBaseMl,
      'onboarding_done': true,
    }).eq('id', user.id);

    await _client.from('hydrapet_states').upsert({
      'user_id': user.id,
      'pet_name': petName.trim().isEmpty ? 'Tirta' : petName.trim(),
      'species': petSpecies,
      'level': 1,
      'xp': 0,
      'mood': 'active',
    });
  }

  Future<void> signOut() => _client.auth.signOut();
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref.watch(supabaseClientProvider));
});
