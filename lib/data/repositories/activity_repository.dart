import '../../core/network/api_client.dart';
import '../../core/storage/local_database.dart';
import '../mock/mock_seed_data.dart';
import '../models/activity_session_model.dart';
import '../models/user_model.dart';

class ActivityRepository {
  ActivityRepository(this._db, [this._api]);

  final LocalDatabase _db;
  final ApiClient? _api;

  Future<List<ActivitySession>> loadActivities({
    required UserProfile currentUser,
    bool isOnline = true,
  }) async {
    final api = _api;
    if (isOnline && api != null && api.enabled) {
      try {
        final res = await api.get('/api/activities');
        final rawList = res['activities'] as List<dynamic>? ?? const [];
        for (final item in rawList) {
          final session = _fromJson(item as Map<String, dynamic>);
          await _db.upsertActivity(session);
        }
      } on ApiUnreachableException {
        // Fallback to local SQLite.
      } on ApiException {
        // Fallback to local SQLite.
      }
    }

    var existing = await _db.getAllActivities();
    if (existing.isEmpty && currentUser.id == MockSeedData.demoUser.id) {
      for (final item in MockSeedData.initialActivities(currentUser)) {
        await _db.upsertActivity(item);
      }
      existing = await _db.getAllActivities();
    }
    return existing;
  }

  Future<ActivitySession> saveActivity(
    ActivitySession session, {
    bool isOnline = false,
  }) async {
    var saved = session;
    final api = _api;
    if (isOnline && api != null && api.enabled) {
      try {
        await api.post('/api/activities', body: _toApiPayload(session));
        saved = session.copyWith(syncStatus: SyncStatus.synced);
      } on ApiUnreachableException {
        saved = session.copyWith(syncStatus: SyncStatus.pendingSync);
      }
    }
    await _db.upsertActivity(saved);
    return saved;
  }

  Future<ActivitySession?> getById(String id) => _db.getActivityById(id);

  Future<int> syncPendingActivities() async {
    final all = await _db.getAllActivities();
    final pending =
        all.where((s) => s.syncStatus == SyncStatus.pendingSync).toList();
    if (pending.isEmpty) return 0;

    final api = _api;
    if (api != null && api.enabled) {
      try {
        await api.post(
          '/api/activities/sync',
          body: {
            'activities': pending.map(_toApiPayload).toList(),
          },
        );
      } on ApiUnreachableException {
        return 0;
      }
    }

    return _db.markAllPendingSynced();
  }

  Map<String, dynamic> _toApiPayload(ActivitySession s) => {
        'id': s.id,
        'sportType': s.sportType.name,
        'title': s.title,
        'notes': s.notes,
        'startedAt': s.startedAt.toUtc().toIso8601String(),
        'durationSeconds': s.durationSeconds,
        'distanceKm': s.distanceKm,
        'calories': s.calories,
        'routePoints': s.routePoints.map((e) => e.toJson()).toList(),
      };

  ActivitySession _fromJson(Map<String, dynamic> json) {
    final routeList = (json['routePoints'] as List<dynamic>? ?? const [])
        .map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
        .toList();
    return ActivitySession(
      id: json['id'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String? ?? 'Atlet Velo',
      sportType: SportType.values.firstWhere(
        (e) => e.name == json['sportType'],
        orElse: () => SportType.run,
      ),
      title: json['title'] as String,
      notes: json['notes'] as String? ?? '',
      startedAt: DateTime.parse(json['startedAt'] as String),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      distanceKm: (json['distanceKm'] as num).toDouble(),
      calories: (json['calories'] as num).toInt(),
      routePoints: routeList,
      syncStatus: SyncStatus.synced,
    );
  }
}
