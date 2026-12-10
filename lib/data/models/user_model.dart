import 'package:flutter/material.dart';

import '../../core/theme/velo_colors.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  expired,
}

enum FlameTier {
  none,
  spark,
  blaze,
  inferno,
  legend;

  static FlameTier fromStreak(int streakDays) {
    if (streakDays <= 0) return FlameTier.none;
    if (streakDays < 7) return FlameTier.spark;
    if (streakDays < 14) return FlameTier.blaze;
    if (streakDays < 30) return FlameTier.inferno;
    return FlameTier.legend;
  }

  String get label {
    switch (this) {
      case FlameTier.none:
        return 'Belum Aktif';
      case FlameTier.spark:
        return 'Spark';
      case FlameTier.blaze:
        return 'Blaze';
      case FlameTier.inferno:
        return 'Inferno';
      case FlameTier.legend:
        return 'Velo Legend';
    }
  }

  String get rangeLabel {
    switch (this) {
      case FlameTier.none:
        return '0 hari';
      case FlameTier.spark:
        return '1–6 hari';
      case FlameTier.blaze:
        return '7–13 hari';
      case FlameTier.inferno:
        return '14–29 hari';
      case FlameTier.legend:
        return '30+ hari';
    }
  }

  Color color(VeloPalette palette) {
    switch (this) {
      case FlameTier.none:
        return palette.textSecondary;
      case FlameTier.spark:
        return palette.amberText;
      case FlameTier.blaze:
        return palette.brandAccent;
      case FlameTier.inferno:
        return palette.plumAccent;
      case FlameTier.legend:
        return palette.irisAccent;
    }
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.hydrationGoalMl = 2000,
    this.stepsGoal = 8000,
    this.streakDays = 0,
    this.coins = 0,
    this.streakFreezeCount = 1,
    this.hasCompletedInitialGoals = false,
    this.squadId,
  });

  final String id;
  final String name;
  final String email;
  final int hydrationGoalMl;
  final int stepsGoal;
  final int streakDays;
  final int coins;
  final int streakFreezeCount;
  final bool hasCompletedInitialGoals;
  final String? squadId;

  FlameTier get flameTier => FlameTier.fromStreak(streakDays);

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Atlet';
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    int? hydrationGoalMl,
    int? stepsGoal,
    int? streakDays,
    int? coins,
    int? streakFreezeCount,
    bool? hasCompletedInitialGoals,
    String? squadId,
    bool clearSquadId = false,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      hydrationGoalMl: hydrationGoalMl ?? this.hydrationGoalMl,
      stepsGoal: stepsGoal ?? this.stepsGoal,
      streakDays: streakDays ?? this.streakDays,
      coins: coins ?? this.coins,
      streakFreezeCount: streakFreezeCount ?? this.streakFreezeCount,
      hasCompletedInitialGoals:
          hasCompletedInitialGoals ?? this.hasCompletedInitialGoals,
      squadId: clearSquadId ? null : (squadId ?? this.squadId),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'hydrationGoalMl': hydrationGoalMl,
        'stepsGoal': stepsGoal,
        'streakDays': streakDays,
        'coins': coins,
        'streakFreezeCount': streakFreezeCount,
        'hasCompletedInitialGoals': hasCompletedInitialGoals,
        'squadId': squadId,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        hydrationGoalMl: (json['hydrationGoalMl'] as num?)?.toInt() ?? 2000,
        stepsGoal: (json['stepsGoal'] as num?)?.toInt() ?? 8000,
        streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
        coins: (json['coins'] as num?)?.toInt() ?? 0,
        streakFreezeCount: (json['streakFreezeCount'] as num?)?.toInt() ?? 1,
        hasCompletedInitialGoals:
            json['hasCompletedInitialGoals'] as bool? ?? false,
        squadId: json['squadId'] as String?,
      );
}
