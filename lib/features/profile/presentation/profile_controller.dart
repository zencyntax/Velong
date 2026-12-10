import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/sync_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../tracker/domain/sport_type.dart';
import '../domain/profile_stats.dart';

class OwnedItemView {
  const OwnedItemView({
    required this.itemId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.equipped,
  });

  final String itemId;
  final String name;
  final String category;
  final int quantity;
  final bool equipped;
}

class ProfileBundle {
  const ProfileBundle({
    required this.workouts,
    required this.exploredCellCount,
    required this.ownedItems,
  });

  final List<WorkoutHistoryItem> workouts;
  final int exploredCellCount;
  final List<OwnedItemView> ownedItems;
}

final profileBundleProvider = FutureProvider<ProfileBundle>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final user = client.auth.currentUser;
  if (user == null) {
    return const ProfileBundle(workouts: [], exploredCellCount: 0, ownedItems: []);
  }

  final workoutRows = await client
      .from('workouts')
      .select()
      .eq('user_id', user.id)
      .order('started_at', ascending: false);

  final workouts = workoutRows.map<WorkoutHistoryItem>((w) {
    final rawRoute = (w['route_geojson'] as List<dynamic>?) ?? const [];
    final pts = rawRoute
        .map<LatLng>((pt) => LatLng(
              (pt['lat'] as num).toDouble(),
              (pt['lng'] as num).toDouble(),
            ))
        .toList();

    return WorkoutHistoryItem(
      id: w['id'] as String,
      sport: SportType.fromCode((w['activity_type'] as String?) ?? 'run'),
      startedAt: DateTime.parse(w['started_at'] as String),
      durationSec: (w['duration_sec'] as num?)?.toInt() ?? 0,
      distanceMeters: (w['distance_m'] as num?)?.toDouble() ?? 0,
      avgPaceSecPerKm: (w['avg_pace_sec_km'] as num?)?.toDouble(),
      calories: (w['calories'] as num?)?.toInt() ?? 0,
      sweatLossMl: (w['sweat_loss_ml'] as num?)?.toInt() ?? 0,
      isMysteryRoute: (w['is_mystery_route'] as bool?) ?? false,
      checkpointsClaimed: (w['checkpoints_claimed'] as num?)?.toInt() ?? 0,
      routePoints: pts,
    );
  }).toList();

  final cells = await client
      .from('explored_cells')
      .select('cell_id')
      .eq('user_id', user.id);

  final invRows = await client
      .from('user_inventory')
      .select('item_id, quantity, equipped, xp_shop_items(name, category)')
      .eq('user_id', user.id);

  final items = invRows.map<OwnedItemView>((r) {
    final meta = r['xp_shop_items'] as Map<String, dynamic>?;
    return OwnedItemView(
      itemId: r['item_id'] as String,
      name: (meta?['name'] as String?) ?? (r['item_id'] as String),
      category: (meta?['category'] as String?) ?? 'pet_gear',
      quantity: (r['quantity'] as num?)?.toInt() ?? 1,
      equipped: (r['equipped'] as bool?) ?? false,
    );
  }).toList();

  return ProfileBundle(
    workouts: workouts,
    exploredCellCount: cells.length,
    ownedItems: items,
  );
});

class ProfileController {
  ProfileController(this._ref);
  final Ref _ref;

  Future<void> updateProfile({
    required String displayName,
    required double weightKg,
    required int dailyWaterBaseMl,
  }) async {
    final client = _ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null) return;
    await client.from('profiles').update({
      'display_name': displayName.trim(),
      'weight_kg': weightKg.clamp(30, 200),
      'daily_water_base_ml': dailyWaterBaseMl.clamp(1000, 5000),
    }).eq('id', user.id);
    _ref.invalidate(profileProvider);
  }

  Future<void> toggleEquipItem(String itemId, bool currentEquipped) async {
    final client = _ref.read(supabaseClientProvider);
    final user = client.auth.currentUser;
    if (user == null) return;
    await client
        .from('user_inventory')
        .update({'equipped': !currentEquipped})
        .eq('user_id', user.id)
        .eq('item_id', itemId);
    _ref.invalidate(profileBundleProvider);
  }
}

final profileControllerProvider = Provider<ProfileController>((ref) {
  return ProfileController(ref);
});
