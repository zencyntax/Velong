enum RankingPeriod {
  weekly('weekly', 'Mingguan'),
  monthly('monthly', 'Bulanan');

  const RankingPeriod(this.code, this.label);
  final String code;
  final String label;
}

enum RankingMetric {
  consistency('consistency', 'Konsistensi'),
  distance('distance', 'Jarak'),
  streak('streak', 'Streak');

  const RankingMetric(this.code, this.label);
  final String code;
  final String label;
}

class FriendRankEntry {
  const FriendRankEntry({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.consistencyPoints,
    required this.distanceMeters,
    required this.currentStreak,
    required this.isMe,
    this.avatarUrl,
  });

  final String userId;
  final String username;
  final String displayName;
  final int consistencyPoints;
  final double distanceMeters;
  final int currentStreak;
  final bool isMe;
  final String? avatarUrl;

  factory FriendRankEntry.fromJson(Map<String, dynamic> j, {required String myId}) {
    return FriendRankEntry(
      userId: j['user_id'] as String,
      username: (j['username'] as String?) ?? 'velo',
      displayName: (j['display_name'] as String?) ?? 'Pengguna Velo',
      consistencyPoints: (j['consistency_points'] as num?)?.toInt() ?? 0,
      distanceMeters: (j['distance_meters'] as num?)?.toDouble() ?? 0,
      currentStreak: (j['current_streak'] as num?)?.toInt() ?? 0,
      isMe: j['user_id'] == myId,
      avatarUrl: j['avatar_url'] as String?,
    );
  }
}

/// Client-side deterministic sorter (used in tests and optimistic fallback).
List<FriendRankEntry> sortFriendRanking(
  List<FriendRankEntry> entries,
  RankingMetric metric,
) {
  final copy = [...entries];
  copy.sort((a, b) {
    final primary = switch (metric) {
      RankingMetric.consistency => b.consistencyPoints.compareTo(a.consistencyPoints),
      RankingMetric.distance => b.distanceMeters.compareTo(a.distanceMeters),
      RankingMetric.streak => b.currentStreak.compareTo(a.currentStreak),
    };
    if (primary != 0) return primary;
    final secondary = b.consistencyPoints.compareTo(a.consistencyPoints);
    if (secondary != 0) return secondary;
    return a.username.compareTo(b.username);
  });
  return copy;
}
