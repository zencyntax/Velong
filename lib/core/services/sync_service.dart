import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../local_db/app_database.dart';
import '../utils/format.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

class SyncService {
  SyncService(this._db, this._client);

  final AppDatabase _db;
  final SupabaseClient _client;

  Future<void> queueWorkout(Map<String, dynamic> rpcParams) =>
      _db.enqueueSync(kind: 'workout', payloadJson: jsonEncode(rpcParams));

  Future<void> queueHydration(Map<String, dynamic> rpcParams) =>
      _db.enqueueSync(kind: 'hydration', payloadJson: jsonEncode(rpcParams));

  /// Attempts to flush all queued offline mutations to Supabase.
  Future<int> flushQueue() async {
    final items = await _db.pendingItems();
    var flushed = 0;
    for (final item in items) {
      try {
        final params = jsonDecode(item.payloadJson) as Map<String, dynamic>;
        if (item.kind == 'workout') {
          await _client.rpc('record_workout_and_sync_state', params: params);
        } else if (item.kind == 'hydration') {
          await _client.rpc('log_hydration_and_evaluate', params: params);
        }
        await _db.removeSyncItem(item.id);
        flushed++;
      } catch (_) {
        break;
      }
    }
    return flushed;
  }

  static String todayKey() => VeloFormat.dayKey(DateTime.now());
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(ref.watch(appDatabaseProvider), ref.watch(supabaseClientProvider));
});
