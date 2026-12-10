import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/sync_service.dart';
import '../domain/friend_ranking_model.dart';

enum FeedScope { public, friends }

class ActivityPostView {
  const ActivityPostView({
    required this.id,
    required this.userId,
    required this.username,
    required this.displayName,
    required this.authorStreak,
    required this.sportCode,
    required this.distanceMeters,
    required this.durationSec,
    required this.avgPaceSecKm,
    required this.sweatLossMl,
    required this.caption,
    required this.visibility,
    required this.kudosCount,
    required this.commentsCount,
    required this.likedByMe,
    required this.photoUrls,
    required this.routePoints,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String username;
  final String displayName;
  final int authorStreak;
  final String sportCode;
  final double distanceMeters;
  final int durationSec;
  final double? avgPaceSecKm;
  final int sweatLossMl;
  final String caption;
  final String visibility;
  final int kudosCount;
  final int commentsCount;
  final bool likedByMe;
  final List<String> photoUrls;
  final List<(double, double)> routePoints;
  final DateTime createdAt;
}

class PostCommentView {
  const PostCommentView({
    required this.id,
    required this.userId,
    required this.username,
    required this.displayName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String username;
  final String displayName;
  final String body;
  final DateTime createdAt;
}

class FriendRequestView {
  const FriendRequestView({
    required this.id,
    required this.requesterId,
    required this.username,
    required this.displayName,
  });

  final String id;
  final String requesterId;
  final String username;
  final String displayName;
}

final socialFeedProvider =
    FutureProvider.family<List<ActivityPostView>, FeedScope>((ref, scope) async {
  final client = ref.watch(supabaseClientProvider);
  final me = client.auth.currentUser;
  if (me == null) return const [];

  var query = client
      .from('activity_posts')
      .select('*, profiles(username, display_name, current_streak), workouts(activity_type, distance_m, duration_sec, avg_pace_sec_km, sweat_loss_ml, route_geojson)');

  if (scope == FeedScope.public) {
    query = query.eq('visibility', 'public');
  } else {
    query = query.inFilter('visibility', ['friends', 'public']).neq('user_id', me.id);
  }

  final rows = await query.order('created_at', ascending: false).limit(40);
  final postIds = rows.map<String>((r) => r['id'] as String).toList();
  final likedRows = postIds.isEmpty
      ? <dynamic>[]
      : await client
          .from('post_kudos')
          .select('post_id')
          .eq('user_id', me.id)
          .inFilter('post_id', postIds);
  final likedIds = {for (final l in likedRows) l['post_id'] as String};

  return rows.map<ActivityPostView>((r) {
    final p = r['profiles'] as Map<String, dynamic>?;
    final w = r['workouts'] as Map<String, dynamic>?;
    final rawRoute = (w?['route_geojson'] as List<dynamic>?) ?? const [];
    final route = rawRoute
        .map<(double, double)>((pt) => (
              (pt['lat'] as num).toDouble(),
              (pt['lng'] as num).toDouble(),
            ))
        .toList();
    final photos = ((r['photo_urls'] as List<dynamic>?) ?? const []).cast<String>();

    return ActivityPostView(
      id: r['id'] as String,
      userId: r['user_id'] as String,
      username: (p?['username'] as String?) ?? 'velo',
      displayName: (p?['display_name'] as String?) ?? 'Pengguna Velo',
      authorStreak: (p?['current_streak'] as num?)?.toInt() ?? 0,
      sportCode: (w?['activity_type'] as String?) ?? 'run',
      distanceMeters: (w?['distance_m'] as num?)?.toDouble() ?? 0,
      durationSec: (w?['duration_sec'] as num?)?.toInt() ?? 0,
      avgPaceSecKm: (w?['avg_pace_sec_km'] as num?)?.toDouble(),
      sweatLossMl: (w?['sweat_loss_ml'] as num?)?.toInt() ?? 0,
      caption: (r['caption'] as String?) ?? '',
      visibility: (r['visibility'] as String?) ?? 'public',
      kudosCount: (r['kudos_count'] as num?)?.toInt() ?? 0,
      commentsCount: (r['comments_count'] as num?)?.toInt() ?? 0,
      likedByMe: likedIds.contains(r['id'] as String),
      photoUrls: photos,
      routePoints: route,
      createdAt: DateTime.parse(r['created_at'] as String),
    );
  }).toList();
});

final postCommentsProvider =
    FutureProvider.family<List<PostCommentView>, String>((ref, postId) async {
  final client = ref.watch(supabaseClientProvider);
  final channel = client.channel('post_comments_$postId')
    ..onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'post_comments',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'post_id',
        value: postId,
      ),
      callback: (_) => ref.invalidateSelf(),
    )
    ..subscribe();
  ref.onDispose(() => client.removeChannel(channel));

  final rows = await client
      .from('post_comments')
      .select()
      .eq('post_id', postId)
      .order('created_at', ascending: true);
  if (rows.isEmpty) return const <PostCommentView>[];
  final uids = rows.map((r) => r['user_id'] as String).toSet().toList();
  final profs = await client
      .from('profiles')
      .select('id, username, display_name')
      .inFilter('id', uids);
  final byId = {for (final p in profs) p['id'] as String: p};
  return rows.map((r) {
    final p = byId[r['user_id'] as String];
    return PostCommentView(
      id: r['id'] as String,
      userId: r['user_id'] as String,
      username: (p?['username'] as String?) ?? 'velo',
      displayName: (p?['display_name'] as String?) ?? 'Pengguna',
      body: r['body'] as String,
      createdAt: DateTime.parse(r['created_at'] as String),
    );
  }).toList();
});

final pendingFriendRequestsProvider = FutureProvider<List<FriendRequestView>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final me = client.auth.currentUser;
  if (me == null) return const [];
  final rows = await client
      .from('friendships')
      .select('id, requester_id, profiles!friendships_requester_id_fkey(username, display_name)')
      .eq('addressee_id', me.id)
      .eq('status', 'pending');

  return rows.map<FriendRequestView>((r) {
    final p = r['profiles'] as Map<String, dynamic>?;
    return FriendRequestView(
      id: r['id'] as String,
      requesterId: r['requester_id'] as String,
      username: (p?['username'] as String?) ?? 'velo',
      displayName: (p?['display_name'] as String?) ?? 'Pengguna',
    );
  }).toList();
});

final friendsRankingProvider = FutureProvider.family<List<FriendRankEntry>,
    ({RankingPeriod period, RankingMetric metric})>((ref, args) async {
  final client = ref.watch(supabaseClientProvider);
  final me = client.auth.currentUser;
  if (me == null) return const [];
  final rows = await client.rpc('get_friends_ranking', params: {
    'p_period': args.period.code,
    'p_metric': args.metric.code,
  }) as List<dynamic>;
  return rows
      .map((r) => FriendRankEntry.fromJson(r as Map<String, dynamic>, myId: me.id))
      .toList();
});

class SocialController {
  SocialController(this._ref);
  final Ref _ref;

  Future<void> publishWorkout({
    required String workoutId,
    required String caption,
    required String visibility,
    File? photoFile,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    final me = client.auth.currentUser;
    if (me == null) throw Exception('Belum login.');

    final photoUrls = <String>[];
    if (photoFile != null) {
      final path = '${me.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await client.storage.from('activity-photos').upload(path, photoFile);
      photoUrls.add(client.storage.from('activity-photos').getPublicUrl(path));
    }

    await client.from('activity_posts').insert({
      'user_id': me.id,
      'workout_id': workoutId,
      'caption': caption.trim(),
      'photo_urls': photoUrls,
      'visibility': visibility,
    });
    _ref.invalidate(socialFeedProvider);
  }

  Future<void> toggleKudos(String postId) async {
    await _ref
        .read(supabaseClientProvider)
        .rpc('toggle_post_kudos', params: {'p_post_id': postId});
    _ref.invalidate(socialFeedProvider);
  }

  Future<void> addComment(String postId, String body) async {
    final client = _ref.read(supabaseClientProvider);
    final me = client.auth.currentUser;
    if (me == null || body.trim().isEmpty) return;
    await client.from('post_comments').insert({
      'post_id': postId,
      'user_id': me.id,
      'body': body.trim(),
    });
    _ref.invalidate(socialFeedProvider);
  }

  Future<void> sendFriendRequest(String username) async {
    final client = _ref.read(supabaseClientProvider);
    final me = client.auth.currentUser;
    if (me == null) return;
    final target = await client
        .from('profiles')
        .select('id')
        .eq('username', username.trim().toLowerCase())
        .maybeSingle();
    if (target == null) throw Exception('Username @$username tidak ditemukan.');
    final targetId = target['id'] as String;
    if (targetId == me.id) throw Exception('Tidak bisa menambahkan diri sendiri.');
    await client.from('friendships').insert({
      'requester_id': me.id,
      'addressee_id': targetId,
      'status': 'pending',
    });
  }

  Future<void> respondFriendRequest(String friendshipId, {required bool accept}) async {
    final client = _ref.read(supabaseClientProvider);
    if (accept) {
      await client.from('friendships').update({'status': 'accepted'}).eq('id', friendshipId);
    } else {
      await client.from('friendships').delete().eq('id', friendshipId);
    }
    _ref.invalidate(pendingFriendRequestsProvider);
    _ref.invalidate(friendsRankingProvider);
  }
}

final socialControllerProvider = Provider<SocialController>((ref) {
  return SocialController(ref);
});
