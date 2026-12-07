import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../data/models/activity_session_model.dart';

/// SQLite storage for activity history and offline sync queue.
class LocalDatabase {
  LocalDatabase({this.customDbPath, this.factory});

  final String? customDbPath;
  final DatabaseFactory? factory;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    DatabaseFactory dbFactory;
    if (factory != null) {
      dbFactory = factory!;
    } else if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      dbFactory = databaseFactoryFfi;
    } else {
      dbFactory = databaseFactory;
    }

    final dbPath = customDbPath ??
        p.join(await dbFactory.getDatabasesPath(), 'velo_local.db');

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE activities (
              id TEXT PRIMARY KEY,
              user_id TEXT NOT NULL,
              user_name TEXT NOT NULL,
              sport_type TEXT NOT NULL,
              title TEXT NOT NULL,
              notes TEXT NOT NULL,
              started_at TEXT NOT NULL,
              duration_seconds INTEGER NOT NULL,
              distance_km REAL NOT NULL,
              calories INTEGER NOT NULL,
              route_points_json TEXT NOT NULL,
              sync_status TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }

  Future<void> upsertActivity(ActivitySession session) async {
    final db = await database;
    await db.insert(
      'activities',
      {
        'id': session.id,
        'user_id': session.userId,
        'user_name': session.userName,
        'sport_type': session.sportType.name,
        'title': session.title,
        'notes': session.notes,
        'started_at': session.startedAt.toIso8601String(),
        'duration_seconds': session.durationSeconds,
        'distance_km': session.distanceKm,
        'calories': session.calories,
        'route_points_json': jsonEncode(
          session.routePoints.map((e) => e.toJson()).toList(),
        ),
        'sync_status': session.syncStatus.name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ActivitySession>> getAllActivities() async {
    final db = await database;
    final rows = await db.query(
      'activities',
      orderBy: 'started_at DESC',
    );
    return rows.map(_rowToSession).toList();
  }

  Future<ActivitySession?> getActivityById(String id) async {
    final db = await database;
    final rows = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _rowToSession(rows.first);
  }

  Future<int> markAllPendingSynced() async {
    final db = await database;
    return db.update(
      'activities',
      {'sync_status': SyncStatus.synced.name},
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.pendingSync.name],
    );
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  ActivitySession _rowToSession(Map<String, Object?> row) {
    final routeList =
        (jsonDecode(row['route_points_json'] as String) as List<dynamic>)
            .map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
            .toList();
    return ActivitySession(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      userName: row['user_name'] as String,
      sportType: SportType.values.firstWhere(
        (e) => e.name == row['sport_type'],
        orElse: () => SportType.run,
      ),
      title: row['title'] as String,
      notes: row['notes'] as String? ?? '',
      startedAt: DateTime.parse(row['started_at'] as String),
      durationSeconds: (row['duration_seconds'] as num).toInt(),
      distanceKm: (row['distance_km'] as num).toDouble(),
      calories: (row['calories'] as num).toInt(),
      routePoints: routeList,
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == row['sync_status'],
        orElse: () => SyncStatus.synced,
      ),
    );
  }
}
