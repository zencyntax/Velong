import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/activity_session_model.dart';
import '../../data/models/user_model.dart';
import '../../features/activity/screens/activity_detail_screen.dart';
import '../../features/activity/screens/activity_prep_screen.dart';
import '../../features/activity/screens/live_tracking_screen.dart';
import '../../features/activity/screens/workout_summary_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/initial_goals_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/edit_goals_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/shell/main_shell_screen.dart';
import '../../features/squad/screens/squad_screen.dart';
import 'route_names.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider.family<GoRouter, bool>((ref, showMapTiles) {
  final refresh = _RouterRefreshNotifier();
  ref.listen<AuthState>(authProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: RoutePaths.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;

      if (auth.status == AuthStatus.unknown) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      const authRoutes = {
        RoutePaths.welcome,
        RoutePaths.login,
        RoutePaths.forgotPassword,
        RoutePaths.register,
      };

      if (!auth.isAuthenticated) {
        if (authRoutes.contains(location)) return null;
        return RoutePaths.welcome;
      }

      final user = auth.user!;
      if (!user.hasCompletedInitialGoals) {
        return location == RoutePaths.initialGoals
            ? null
            : RoutePaths.initialGoals;
      }

      if (location == RoutePaths.splash ||
          location == RoutePaths.initialGoals ||
          authRoutes.contains(location)) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.initialGoals,
        builder: (_, _) => const InitialGoalsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.activity,
                builder: (_, _) => ActivityPrepScreen(
                  showMapTiles: showMapTiles,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.squad,
                builder: (_, _) => const SquadScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: RoutePaths.liveTracking,
        builder: (_, _) => LiveTrackingScreen(showMapTiles: showMapTiles),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: RoutePaths.workoutSummary,
        builder: (_, state) {
          final draft = state.extra as ActivitySession;
          return WorkoutSummaryScreen(
            draft: draft,
            showMapTiles: showMapTiles,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '${RoutePaths.activityDetail}/:id',
        builder: (_, state) => ActivityDetailScreen(
          activityId: state.pathParameters['id'] ?? '',
          showMapTiles: showMapTiles,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: RoutePaths.editGoals,
        builder: (_, _) => const EditGoalsScreen(),
      ),
    ],
  );
});
