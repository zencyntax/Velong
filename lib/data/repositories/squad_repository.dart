import 'dart:convert';
import 'dart:math';

import '../../core/network/api_client.dart';
import '../../core/storage/local_prefs.dart';
import '../mock/mock_seed_data.dart';
import '../models/activity_session_model.dart';
import '../models/squad_model.dart';
import '../models/user_model.dart';

class SquadException implements Exception {
  const SquadException(this.message);
  final String message;

  @override
  String toString() => message;
}

class SquadRepository {
  SquadRepository(this._prefs, [this._api]);

  final LocalPrefs _prefs;
  final ApiClient? _api;

  Squad? loadSavedSquad(UserProfile user) {
    final raw = _prefs.getSquadJson();
    if (raw != null && raw.isNotEmpty) {
      try {
        return _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Fallback to seed if corrupted.
      }
    }
    if (user.squadId == 'squad-jkt') {
      final seeded = MockSeedData.sampleSquadJkt(user);
      saveSquad(seeded);
      return seeded;
    }
    if (user.squadId == 'squad-pagi') {
      final seeded = MockSeedData.sampleSquadPagi(user);
      saveSquad(seeded);
      return seeded;
    }
    return null;
  }

  Future<Squad?> fetchSquad(UserProfile user) async {
    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.get('/api/squads/me');
        final rawSquad = res['squad'] as Map<String, dynamic>?;
        if (rawSquad == null) {
          await saveSquad(null);
          return null;
        }
        final squad = _fromJson(rawSquad);
        await saveSquad(squad);
        return squad;
      } on ApiUnreachableException {
        // Fallback to cached squad.
      } on ApiException {
        // Fallback to cached squad.
      }
    }
    return loadSavedSquad(user);
  }

  Future<void> saveSquad(Squad? squad) {
    if (squad == null) return _prefs.saveSquadJson(null);
    return _prefs.saveSquadJson(jsonEncode(_toJson(squad)));
  }

  Future<Squad> createSquad({
    required String name,
    required UserProfile user,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 3) {
      throw const SquadException('Nama squad minimal 3 karakter.');
    }

    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post('/api/squads', body: {'name': trimmed});
        final squad = _fromJson(res['squad'] as Map<String, dynamic>);
        await saveSquad(squad);
        return squad;
      } on ApiException catch (e) {
        throw SquadException(e.message);
      } on ApiUnreachableException {
        // Fallback locally.
      }
    }

    final codeNum = 1000 + Random().nextInt(8999);
    final squad = Squad(
      id: 'squad-${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      inviteCode: 'VELO-$codeNum',
      weeklyGoalPoints: 1500,
      members: [
        SquadMember(
          id: user.id,
          name: user.name,
          initials: user.initials,
          weeklyDistanceKm: 0,
          weeklyPoints: 0,
          isCurrentUser: true,
        ),
      ],
      feed: const [],
    );
    await saveSquad(squad);
    return squad;
  }

  Future<Squad> joinByCode({
    required String inviteCode,
    required UserProfile user,
  }) async {
    final normalized = inviteCode.trim().toUpperCase();

    final api = _api;
    if (api != null && api.enabled) {
      try {
        final res = await api.post(
          '/api/squads/join',
          body: {'inviteCode': normalized},
        );
        final squad = _fromJson(res['squad'] as Map<String, dynamic>);
        await saveSquad(squad);
        return squad;
      } on ApiException catch (e) {
        throw SquadException(e.message);
      } on ApiUnreachableException {
        // Fallback locally.
      }
    }

    if (normalized == 'VELO-2026') {
      final squad = MockSeedData.sampleSquadJkt(user);
      await saveSquad(squad);
      return squad;
    }
    if (normalized == 'PAGI-901') {
      final squad = MockSeedData.sampleSquadPagi(user);
      await saveSquad(squad);
      return squad;
    }
    throw const SquadException(
      'Kode undangan tidak ditemukan. Coba VELO-2026 atau PAGI-901.',
    );
  }

  Future<void> leaveSquadRemote() async {
    final api = _api;
    if (api != null && api.enabled) {
      try {
        await api.post('/api/squads/leave');
      } on ApiUnreachableException {
        // Continue clearing local squad state.
      } on ApiException {
        // Continue clearing local squad state.
      }
    }
    await saveSquad(null);
  }

  Future<Squad> publishActivityToSquad({
    required Squad squad,
    required ActivitySession session,
  }) async {
    final earnedPoints = max(20, (session.distanceKm * 25).round());
    final updatedMembers = squad.members.map((m) {
      if (m.id == session.userId || m.isCurrentUser) {
        return m.copyWith(
          weeklyDistanceKm: m.weeklyDistanceKm + session.distanceKm,
          weeklyPoints: m.weeklyPoints + earnedPoints,
        );
      }
      return m;
    }).toList();

    final newItem = SquadFeedItem(
      id: 'feed-${session.id}',
      activityId: session.id,
      memberName: session.userName,
      memberInitials: _initials(session.userName),
      sportType: session.sportType,
      title: session.title,
      distanceKm: session.distanceKm,
      durationSeconds: session.durationSeconds,
      createdAt: session.startedAt,
    );

    final updated = squad.copyWith(
      members: updatedMembers,
      feed: [newItem, ...squad.feed],
    );
    await saveSquad(updated);
    return updated;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> _toJson(Squad s) => {
        'id': s.id,
        'name': s.name,
        'inviteCode': s.inviteCode,
        'weeklyGoalPoints': s.weeklyGoalPoints,
        'members': s.members
            .map((m) => {
                  'id': m.id,
                  'name': m.name,
                  'initials': m.initials,
                  'weeklyDistanceKm': m.weeklyDistanceKm,
                  'weeklyPoints': m.weeklyPoints,
                  'isCurrentUser': m.isCurrentUser,
                })
            .toList(),
        'feed': s.feed
            .map((f) => {
                  'id': f.id,
                  'activityId': f.activityId,
                  'memberName': f.memberName,
                  'memberInitials': f.memberInitials,
                  'sportType': f.sportType.name,
                  'title': f.title,
                  'distanceKm': f.distanceKm,
                  'durationSeconds': f.durationSeconds,
                  'createdAt': f.createdAt.toIso8601String(),
                })
            .toList(),
      };

  Squad _fromJson(Map<String, dynamic> json) => Squad(
        id: json['id'] as String,
        name: json['name'] as String,
        inviteCode: json['inviteCode'] as String,
        weeklyGoalPoints: (json['weeklyGoalPoints'] as num).toInt(),
        members: (json['members'] as List<dynamic>)
            .map((e) => SquadMember(
                  id: e['id'] as String,
                  name: e['name'] as String,
                  initials: e['initials'] as String,
                  weeklyDistanceKm:
                      (e['weeklyDistanceKm'] as num).toDouble(),
                  weeklyPoints: (e['weeklyPoints'] as num).toInt(),
                  isCurrentUser: e['isCurrentUser'] as bool? ?? false,
                ))
            .toList(),
        feed: (json['feed'] as List<dynamic>)
            .map((e) => SquadFeedItem(
                  id: e['id'] as String,
                  activityId: e['activityId'] as String,
                  memberName: e['memberName'] as String,
                  memberInitials: e['memberInitials'] as String,
                  sportType: SportType.values.firstWhere(
                    (s) => s.name == e['sportType'],
                    orElse: () => SportType.run,
                  ),
                  title: e['title'] as String,
                  distanceKm: (e['distanceKm'] as num).toDouble(),
                  durationSeconds: (e['durationSeconds'] as num).toInt(),
                  createdAt: DateTime.parse(e['createdAt'] as String),
                ))
            .toList(),
      );
}
