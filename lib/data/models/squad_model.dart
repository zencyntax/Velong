import 'activity_session_model.dart';

class SquadMember {
  const SquadMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.weeklyDistanceKm,
    required this.weeklyPoints,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String initials;
  final double weeklyDistanceKm;
  final int weeklyPoints;
  final bool isCurrentUser;

  SquadMember copyWith({
    String? id,
    String? name,
    String? initials,
    double? weeklyDistanceKm,
    int? weeklyPoints,
    bool? isCurrentUser,
  }) {
    return SquadMember(
      id: id ?? this.id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      weeklyDistanceKm: weeklyDistanceKm ?? this.weeklyDistanceKm,
      weeklyPoints: weeklyPoints ?? this.weeklyPoints,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}

class SquadFeedItem {
  const SquadFeedItem({
    required this.id,
    required this.activityId,
    required this.memberName,
    required this.memberInitials,
    required this.sportType,
    required this.title,
    required this.distanceKm,
    required this.durationSeconds,
    required this.createdAt,
  });

  final String id;
  final String activityId;
  final String memberName;
  final String memberInitials;
  final SportType sportType;
  final String title;
  final double distanceKm;
  final int durationSeconds;
  final DateTime createdAt;

  String get formattedDuration {
    final mins = durationSeconds ~/ 60;
    final secs = durationSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}d';
  }
}

class Squad {
  const Squad({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.weeklyGoalPoints,
    required this.members,
    required this.feed,
  });

  final String id;
  final String name;
  final String inviteCode;
  final int weeklyGoalPoints;
  final List<SquadMember> members;
  final List<SquadFeedItem> feed;

  int get totalWeeklyPoints =>
      members.fold(0, (sum, m) => sum + m.weeklyPoints);

  double get weeklyGoalProgress =>
      weeklyGoalPoints <= 0
          ? 0
          : (totalWeeklyPoints / weeklyGoalPoints).clamp(0.0, 1.0);

  List<SquadMember> get sortedLeaderboard {
    final copy = [...members];
    copy.sort((a, b) => b.weeklyPoints.compareTo(a.weeklyPoints));
    return copy;
  }

  Squad copyWith({
    String? id,
    String? name,
    String? inviteCode,
    int? weeklyGoalPoints,
    List<SquadMember>? members,
    List<SquadFeedItem>? feed,
  }) {
    return Squad(
      id: id ?? this.id,
      name: name ?? this.name,
      inviteCode: inviteCode ?? this.inviteCode,
      weeklyGoalPoints: weeklyGoalPoints ?? this.weeklyGoalPoints,
      members: members ?? this.members,
      feed: feed ?? this.feed,
    );
  }
}
