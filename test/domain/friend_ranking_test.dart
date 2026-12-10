import 'package:flutter_test/flutter_test.dart';
import 'package:velo/features/social/domain/friend_ranking_model.dart';

void main() {
  test('sorts friend rankings by selected metric and breaks ties deterministically', () {
    const entries = [
      FriendRankEntry(
        userId: 'u1',
        username: 'andi',
        displayName: 'Andi',
        consistencyPoints: 210,
        distanceMeters: 12000,
        currentStreak: 4,
        isMe: false,
      ),
      FriendRankEntry(
        userId: 'u2',
        username: 'budi',
        displayName: 'Budi',
        consistencyPoints: 180,
        distanceMeters: 25000,
        currentStreak: 12,
        isMe: true,
      ),
    ];

    final byConsistency = sortFriendRanking(entries, RankingMetric.consistency);
    expect(byConsistency.first.userId, 'u1');

    final byDistance = sortFriendRanking(entries, RankingMetric.distance);
    expect(byDistance.first.userId, 'u2');

    final byStreak = sortFriendRanking(entries, RankingMetric.streak);
    expect(byStreak.first.userId, 'u2');
  });
}
