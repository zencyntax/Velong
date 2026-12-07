import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:velo/core/storage/local_database.dart';
import 'package:velo/data/models/activity_session_model.dart';
import 'package:velo/data/repositories/activity_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('Offline activity persists as pendingSync and syncs cleanly', () async {
    final db = LocalDatabase(
      customDbPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );
    final repo = ActivityRepository(db);

    final offlineSession = ActivitySession(
      id: 'offline-1',
      userId: 'user-1',
      userName: 'Raka',
      sportType: SportType.run,
      title: 'Lari Tanpa Sinyal',
      startedAt: DateTime(2026, 12, 3, 6, 30),
      durationSeconds: 900,
      distanceKm: 2.5,
      calories: 180,
      routePoints: const [
        RoutePoint(latitude: -6.21, longitude: 106.82),
        RoutePoint(latitude: -6.212, longitude: 106.822),
      ],
      syncStatus: SyncStatus.pendingSync,
    );

    await repo.saveActivity(offlineSession);

    final beforeSync = await db.getAllActivities();
    expect(beforeSync.length, 1);
    expect(beforeSync.first.syncStatus, SyncStatus.pendingSync);

    final syncedCount = await repo.syncPendingActivities();
    expect(syncedCount, 1);

    final afterSync = await repo.getById('offline-1');
    expect(afterSync?.syncStatus, SyncStatus.synced);

    await db.close();
  });
}
