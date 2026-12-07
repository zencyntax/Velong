import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:velo/core/network/api_client.dart';
import 'package:velo/core/storage/local_database.dart';
import 'package:velo/core/storage/local_prefs.dart';
import 'package:velo/data/models/activity_session_model.dart';
import 'package:velo/data/repositories/activity_repository.dart';
import 'package:velo/data/repositories/auth_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('HybridAuthRepository logs in via HTTP API and stores JWT token',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = LocalPrefs(await SharedPreferences.getInstance());

    final mockHttp = MockClient((req) async {
      if (req.url.path == '/api/auth/login') {
        return http.Response(
          jsonEncode({
            'token': 'jwt_real_token_123',
            'user': {
              'id': 'u-backend-1',
              'name': 'Raka Backend',
              'email': 'raka.pratama@velo.id',
              'hydrationGoalMl': 2500,
              'stepsGoal': 10000,
              'streakDays': 12,
              'coins': 500,
              'streakFreezeCount': 2,
              'hasCompletedInitialGoals': true,
              'squadId': null,
            },
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final api = ApiClient(
      prefs: prefs,
      httpClient: mockHttp,
      baseUrl: 'http://localhost:3000',
    );
    final repo = HybridAuthRepository(prefs, api);

    final user = await repo.loginWithEmail(
      email: 'raka.pratama@velo.id',
      password: 'password123',
    );

    expect(user.id, 'u-backend-1');
    expect(user.hydrationGoalMl, 2500);
    expect(prefs.getSessionToken(), 'jwt_real_token_123');
    api.dispose();
  });

  test('ApiClient triggers onSessionExpired on 401 SESSION_EXPIRED', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = LocalPrefs(await SharedPreferences.getInstance());
    await prefs.saveSessionToken('expired_jwt');

    var expiredTriggered = false;
    final mockHttp = MockClient((req) async {
      expect(req.headers['Authorization'], 'Bearer expired_jwt');
      return http.Response(
        jsonEncode({
          'error': 'Sesi Anda telah berakhir.',
          'code': 'SESSION_EXPIRED',
        }),
        401,
      );
    });

    final api = ApiClient(
      prefs: prefs,
      httpClient: mockHttp,
      baseUrl: 'http://localhost:3000',
      onSessionExpired: () => expiredTriggered = true,
    );

    await expectLater(
      () => api.get('/api/users/me'),
      throwsA(isA<ApiException>()),
    );
    expect(expiredTriggered, isTrue);
    api.dispose();
  });

  test('ActivityRepository batch-syncs pending SQLite sessions via HTTP API',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = LocalPrefs(await SharedPreferences.getInstance());
    await prefs.saveSessionToken('jwt_ok');

    final db = LocalDatabase(
      customDbPath: inMemoryDatabasePath,
      factory: databaseFactoryFfi,
    );

    List<dynamic>? syncedPayload;
    final mockHttp = MockClient((req) async {
      if (req.url.path == '/api/activities/sync') {
        final decoded = jsonDecode(req.body) as Map<String, dynamic>;
        syncedPayload = decoded['activities'] as List<dynamic>;
        return http.Response(
          jsonEncode({'syncedCount': syncedPayload!.length, 'activities': []}),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final api = ApiClient(
      prefs: prefs,
      httpClient: mockHttp,
      baseUrl: 'http://localhost:3000',
    );
    final repo = ActivityRepository(db, api);

    final pending = ActivitySession(
      id: 'act-offline-99',
      userId: 'u1',
      userName: 'Raka',
      sportType: SportType.bike,
      title: 'Gowes Offline',
      startedAt: DateTime.utc(2026, 12, 7, 6, 0),
      durationSeconds: 1800,
      distanceKm: 12.5,
      calories: 380,
      routePoints: const [RoutePoint(latitude: -6.2, longitude: 106.8)],
      syncStatus: SyncStatus.pendingSync,
    );

    await repo.saveActivity(pending, isOnline: false);
    final count = await repo.syncPendingActivities();

    expect(count, 1);
    expect(syncedPayload?.length, 1);
    final stored = await repo.getById('act-offline-99');
    expect(stored?.syncStatus, SyncStatus.synced);

    await db.close();
    api.dispose();
  });
}
