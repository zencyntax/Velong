import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/habit_repository.dart';
import '../../data/repositories/squad_repository.dart';
import '../network/api_client.dart';
import '../storage/local_database.dart';
import '../storage/local_prefs.dart';

final localPrefsProvider = Provider<LocalPrefs>((ref) {
  throw UnimplementedError('localPrefsProvider must be overridden at startup');
});

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final db = LocalDatabase();
  ref.onDispose(db.close);
  return db;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(prefs: ref.watch(localPrefsProvider));
  ref.onDispose(client.dispose);
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return HybridAuthRepository(
    ref.watch(localPrefsProvider),
    ref.watch(apiClientProvider),
  );
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository(
    ref.watch(localPrefsProvider),
    ref.watch(apiClientProvider),
  );
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(
    ref.watch(localDatabaseProvider),
    ref.watch(apiClientProvider),
  );
});

final squadRepositoryProvider = Provider<SquadRepository>((ref) {
  return SquadRepository(
    ref.watch(localPrefsProvider),
    ref.watch(apiClientProvider),
  );
});
