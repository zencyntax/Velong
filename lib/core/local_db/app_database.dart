import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class LocalTrackPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get altitude => real().nullable()();
  RealColumn get accuracy => real().withDefault(const Constant(0))();
  DateTimeColumn get recordedAt => dateTime()();
}

class PendingSyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()(); // 'workout' | 'hydration'
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [LocalTrackPoints, PendingSyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'velo_local'));

  @override
  int get schemaVersion => 1;

  Future<void> appendTrackPoint({
    required String sessionId,
    required double lat,
    required double lng,
    double? altitude,
    double accuracy = 0,
    required DateTime recordedAt,
  }) =>
      into(localTrackPoints).insert(
        LocalTrackPointsCompanion.insert(
          sessionId: sessionId,
          lat: lat,
          lng: lng,
          altitude: Value(altitude),
          accuracy: Value(accuracy),
          recordedAt: recordedAt,
        ),
      );

  Future<List<LocalTrackPoint>> pointsForSession(String sessionId) =>
      (select(localTrackPoints)
            ..where((t) => t.sessionId.equals(sessionId))
            ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]))
          .get();

  Future<void> clearSessionPoints(String sessionId) =>
      (delete(localTrackPoints)..where((t) => t.sessionId.equals(sessionId))).go();

  Future<int> enqueueSync({required String kind, required String payloadJson}) =>
      into(pendingSyncQueue).insert(
        PendingSyncQueueCompanion.insert(kind: kind, payloadJson: payloadJson),
      );

  Future<List<PendingSyncQueueData>> pendingItems() =>
      (select(pendingSyncQueue)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Future<void> removeSyncItem(int id) =>
      (delete(pendingSyncQueue)..where((t) => t.id.equals(id))).go();
}
