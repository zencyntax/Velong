import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/sync_service.dart';
import '../../../core/utils/format.dart';
import '../../auth/presentation/auth_controller.dart';

class UserMissionView {
  const UserMissionView({
    required this.id,
    required this.missionId,
    required this.cadence,
    required this.title,
    required this.description,
    required this.progressValue,
    required this.targetValue,
    required this.rewardXp,
    required this.rewardCoins,
    this.completedAt,
    this.claimedAt,
  });

  final String id;
  final String missionId;
  final String cadence;
  final String title;
  final String description;
  final int progressValue;
  final int targetValue;
  final int rewardXp;
  final int rewardCoins;
  final DateTime? completedAt;
  final DateTime? claimedAt;

  bool get isCompleted => completedAt != null || progressValue >= targetValue;
  bool get isClaimed => claimedAt != null;
  double get ratio => targetValue <= 0 ? 1.0 : (progressValue / targetValue).clamp(0.0, 1.0);
}

class ShopItemView {
  const ShopItemView({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.priceCoins,
    this.ownedQty = 0,
  });

  final String id;
  final String category;
  final String name;
  final String description;
  final int priceCoins;
  final int ownedQty;
}

class DuoStreakView {
  const DuoStreakView({
    required this.id,
    required this.partnerId,
    required this.partnerName,
    required this.partnerUsername,
    required this.currentStreak,
    required this.status,
    required this.partnerDoneToday,
    required this.meDoneToday,
  });

  final String id;
  final String partnerId;
  final String partnerName;
  final String partnerUsername;
  final int currentStreak;
  final String status;
  final bool partnerDoneToday;
  final bool meDoneToday;
}

class LeagueMemberView {
  const LeagueMemberView({
    required this.userId,
    required this.displayName,
    required this.username,
    required this.score,
    required this.isMe,
  });

  final String userId;
  final String displayName;
  final String username;
  final int score;
  final bool isMe;
}

final missionsProvider = FutureProvider<List<UserMissionView>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) return const [];

  final now = DateTime.now();
  final todayKey = VeloFormat.dayKey(VeloCalendar.today(now));
  final weekKey = VeloFormat.dayKey(VeloCalendar.weekStart(now));

  // Ensure current period user_missions exist from catalog
  final catalog = await client.from('missions').select();
  for (final m in catalog) {
    final cadence = m['cadence'] as String;
    final period = cadence == 'weekly' ? weekKey : todayKey;
    await client.from('user_missions').upsert({
      'user_id': user.id,
      'mission_id': m['id'],
      'period_start': period,
      'target_value': m['target_value'],
    }, onConflict: 'user_id,mission_id,period_start', ignoreDuplicates: true);
  }

  final rows = await client
      .from('user_missions')
      .select('*, missions(*)')
      .eq('user_id', user.id)
      .inFilter('period_start', [todayKey, weekKey]);

  return rows.map<UserMissionView>((r) {
    final m = r['missions'] as Map<String, dynamic>;
    return UserMissionView(
      id: r['id'] as String,
      missionId: r['mission_id'] as String,
      cadence: m['cadence'] as String,
      title: m['title'] as String,
      description: m['description'] as String,
      progressValue: (r['progress_value'] as num).toInt(),
      targetValue: (r['target_value'] as num).toInt(),
      rewardXp: (m['reward_xp'] as num).toInt(),
      rewardCoins: (m['reward_coins'] as num).toInt(),
      completedAt: r['completed_at'] != null ? DateTime.tryParse(r['completed_at'] as String) : null,
      claimedAt: r['claimed_at'] != null ? DateTime.tryParse(r['claimed_at'] as String) : null,
    );
  }).toList();
});

final shopItemsProvider = FutureProvider<List<ShopItemView>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  final items = await client.from('xp_shop_items').select().order('price_coins');
  final inv = user == null
      ? <dynamic>[]
      : await client.from('user_inventory').select().eq('user_id', user.id);
  final owned = {for (final i in inv) i['item_id'] as String: (i['quantity'] as num).toInt()};

  return items
      .map<ShopItemView>((i) => ShopItemView(
            id: i['id'] as String,
            category: i['category'] as String,
            name: i['name'] as String,
            description: i['description'] as String,
            priceCoins: (i['price_coins'] as num).toInt(),
            ownedQty: owned[i['id'] as String] ?? 0,
          ))
      .toList();
});

final duoStreakProvider = FutureProvider<List<DuoStreakView>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) return const [];
  final todayKey = SyncService.todayKey();

  // Best-effort realtime invalidation; HTTP select remains primary so socket
  // drops never break the Duo Streak card.
  final channel = client.channel('duo_streaks_${user.id}')
    ..onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'duo_streaks',
      callback: (_) => ref.invalidateSelf(),
    )
    ..subscribe();
  ref.onDispose(() => client.removeChannel(channel));

  final mine = await client
      .from('duo_streaks')
      .select()
      .or('user_a.eq.${user.id},user_b.eq.${user.id}');
  if (mine.isEmpty) return const <DuoStreakView>[];

  final partnerIds = mine
      .map((r) => (r['user_a'] == user.id ? r['user_b'] : r['user_a']) as String)
      .toSet()
      .toList();
  final profs = await client
      .from('profiles')
      .select('id, username, display_name')
      .inFilter('id', partnerIds);
  final byId = {for (final p in profs) p['id'] as String: p};

  return mine.map((r) {
    final isA = r['user_a'] == user.id;
    final partnerId = (isA ? r['user_b'] : r['user_a']) as String;
    final p = byId[partnerId];
    final meDate = (isA ? r['last_a_qualified_date'] : r['last_b_qualified_date']) as String?;
    final partnerDate =
        (isA ? r['last_b_qualified_date'] : r['last_a_qualified_date']) as String?;
    return DuoStreakView(
      id: r['id'] as String,
      partnerId: partnerId,
      partnerName: (p?['display_name'] as String?) ?? 'Teman Velo',
      partnerUsername: (p?['username'] as String?) ?? 'velo',
      currentStreak: (r['current_duo_streak'] as num?)?.toInt() ?? 0,
      status: (r['status'] as String?) ?? 'active',
      meDoneToday: meDate == todayKey,
      partnerDoneToday: partnerDate == todayKey,
    );
  }).toList();
});

final leagueMembersProvider = FutureProvider<List<LeagueMemberView>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final profile = await ref.watch(profileProvider.future);
  if (profile == null) return const [];
  final weekKey = VeloFormat.dayKey(VeloCalendar.weekStart(DateTime.now()));
  final league = await client
      .from('leagues')
      .select('id')
      .eq('week_start', weekKey)
      .eq('tier', profile.activeLeagueTier)
      .maybeSingle();
  if (league == null) return const [];

  final rows = await client
      .from('league_members')
      .select('user_id, consistency_score, profiles(username, display_name)')
      .eq('league_id', league['id'])
      .order('consistency_score', ascending: false);

  return rows.map<LeagueMemberView>((r) {
    final p = r['profiles'] as Map<String, dynamic>?;
    return LeagueMemberView(
      userId: r['user_id'] as String,
      displayName: (p?['display_name'] as String?) ?? 'Pengguna',
      username: (p?['username'] as String?) ?? 'velo',
      score: (r['consistency_score'] as num?)?.toInt() ?? 0,
      isMe: r['user_id'] == profile.id,
    );
  }).toList();
});

class GamificationController {
  GamificationController(this._ref);
  final Ref _ref;

  Future<void> claimMission(String userMissionId) async {
    await _ref.read(supabaseClientProvider).rpc(
      'claim_mission_reward',
      params: {'p_user_mission_id': userMissionId},
    );
    _ref.invalidate(missionsProvider);
    _ref.invalidate(profileProvider);
  }

  Future<void> buyItem(String itemId) async {
    await _ref.read(supabaseClientProvider).rpc(
      'purchase_shop_item',
      params: {'p_item_id': itemId},
    );
    _ref.invalidate(shopItemsProvider);
    _ref.invalidate(profileProvider);
  }

  Future<void> startDuoStreakWithUsername(String username) async {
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
    if (targetId == me.id) throw Exception('Tidak bisa membuat Duo Streak dengan diri sendiri.');
    await client.from('duo_streaks').insert({
      'user_a': me.id,
      'user_b': targetId,
      'status': 'active',
    });
  }
}

final gamificationControllerProvider = Provider<GamificationController>((ref) {
  return GamificationController(ref);
});
