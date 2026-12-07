import '../models/activity_session_model.dart';
import '../models/squad_model.dart';
import '../models/user_model.dart';

class MockSeedData {
  const MockSeedData._();

  static const demoEmail = 'raka.pratama@velo.id';
  static const demoEmailAlt = 'raka@velo.app';
  static const demoPassword = 'password123';

  static const demoUser = UserProfile(
    id: 'user-raka',
    name: 'Raka Pratama',
    email: demoEmail,
    hydrationGoalMl: 2000,
    stepsGoal: 8000,
    streakDays: 7,
    coins: 340,
    streakFreezeCount: 2,
    hasCompletedInitialGoals: true,
    squadId: 'squad-jkt',
  );

  static const sampleRouteRun = [
    RoutePoint(latitude: -6.2146, longitude: 106.8205),
    RoutePoint(latitude: -6.2122, longitude: 106.8213),
    RoutePoint(latitude: -6.2098, longitude: 106.8221),
    RoutePoint(latitude: -6.2082, longitude: 106.8240),
    RoutePoint(latitude: -6.2105, longitude: 106.8256),
    RoutePoint(latitude: -6.2134, longitude: 106.8232),
  ];

  static const sampleRouteBike = [
    RoutePoint(latitude: -6.2240, longitude: 106.8090),
    RoutePoint(latitude: -6.2205, longitude: 106.8120),
    RoutePoint(latitude: -6.2170, longitude: 106.8165),
    RoutePoint(latitude: -6.2140, longitude: 106.8200),
    RoutePoint(latitude: -6.2110, longitude: 106.8235),
  ];

  static const sampleRouteWalk = [
    RoutePoint(latitude: -6.2055, longitude: 106.8270),
    RoutePoint(latitude: -6.2044, longitude: 106.8285),
    RoutePoint(latitude: -6.2032, longitude: 106.8276),
    RoutePoint(latitude: -6.2041, longitude: 106.8260),
  ];

  static List<ActivitySession> initialActivities(UserProfile user) {
    final now = DateTime.now();
    return [
      ActivitySession(
        id: 'act-1',
        userId: user.id,
        userName: user.name,
        sportType: SportType.run,
        title: 'Lari Pagi GBK',
        notes: 'Pace stabil, cuaca cerah.',
        startedAt: now.subtract(const Duration(days: 1, hours: 3)),
        durationSeconds: 1840,
        distanceKm: 5.24,
        calories: 368,
        routePoints: sampleRouteRun,
      ),
      ActivitySession(
        id: 'act-2',
        userId: user.id,
        userName: user.name,
        sportType: SportType.bike,
        title: 'Gowes Sudirman Loop',
        notes: 'Rute rata, traffic lancar.',
        startedAt: now.subtract(const Duration(days: 2, hours: 5)),
        durationSeconds: 2710,
        distanceKm: 16.4,
        calories: 495,
        routePoints: sampleRouteBike,
      ),
      ActivitySession(
        id: 'act-3',
        userId: user.id,
        userName: user.name,
        sportType: SportType.walk,
        title: 'Jalan Sore Taman',
        notes: 'Pendinginan santai setelah kerja.',
        startedAt: now.subtract(const Duration(days: 4, hours: 1)),
        durationSeconds: 1520,
        distanceKm: 2.35,
        calories: 140,
        routePoints: sampleRouteWalk,
      ),
    ];
  }

  static Squad sampleSquadJkt(UserProfile user) {
    final now = DateTime.now();
    return Squad(
      id: 'squad-jkt',
      name: 'Velo Runners JKT',
      inviteCode: 'VELO-2026',
      weeklyGoalPoints: 2500,
      members: [
        const SquadMember(
          id: 'm-nadia',
          name: 'Nadia Kusuma',
          initials: 'NK',
          weeklyDistanceKm: 28.4,
          weeklyPoints: 740,
        ),
        SquadMember(
          id: user.id,
          name: user.name,
          initials: user.initials,
          weeklyDistanceKm: 21.6,
          weeklyPoints: 580,
          isCurrentUser: true,
        ),
        const SquadMember(
          id: 'm-dimas',
          name: 'Dimas Aditya',
          initials: 'DA',
          weeklyDistanceKm: 16.2,
          weeklyPoints: 430,
        ),
        const SquadMember(
          id: 'm-sinta',
          name: 'Sinta Wijaya',
          initials: 'SW',
          weeklyDistanceKm: 11.8,
          weeklyPoints: 310,
        ),
      ],
      feed: [
        SquadFeedItem(
          id: 'feed-1',
          activityId: 'act-1',
          memberName: 'Nadia Kusuma',
          memberInitials: 'NK',
          sportType: SportType.run,
          title: 'Interval 6K Kemang',
          distanceKm: 6.1,
          durationSeconds: 1980,
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        SquadFeedItem(
          id: 'feed-2',
          activityId: 'act-2',
          memberName: 'Dimas Aditya',
          memberInitials: 'DA',
          sportType: SportType.bike,
          title: 'Gowes Subuh Car Free',
          distanceKm: 14.5,
          durationSeconds: 2400,
          createdAt: now.subtract(const Duration(hours: 6)),
        ),
        SquadFeedItem(
          id: 'feed-3',
          activityId: 'act-3',
          memberName: 'Sinta Wijaya',
          memberInitials: 'SW',
          sportType: SportType.walk,
          title: 'Jalan Pagi 4K',
          distanceKm: 4.0,
          durationSeconds: 2650,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ],
    );
  }

  static Squad sampleSquadPagi(UserProfile user) {
    final now = DateTime.now();
    return Squad(
      id: 'squad-pagi',
      name: 'Tim Pagi Sehat',
      inviteCode: 'PAGI-901',
      weeklyGoalPoints: 1800,
      members: [
        const SquadMember(
          id: 'm-bagas',
          name: 'Bagas Mahendra',
          initials: 'BM',
          weeklyDistanceKm: 19.0,
          weeklyPoints: 510,
        ),
        SquadMember(
          id: user.id,
          name: user.name,
          initials: user.initials,
          weeklyDistanceKm: 8.5,
          weeklyPoints: 230,
          isCurrentUser: true,
        ),
      ],
      feed: [
        SquadFeedItem(
          id: 'feed-p1',
          activityId: 'act-1',
          memberName: 'Bagas Mahendra',
          memberInitials: 'BM',
          sportType: SportType.walk,
          title: 'Jalan Cepat Pagi',
          distanceKm: 5.0,
          durationSeconds: 3100,
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
      ],
    );
  }
}
