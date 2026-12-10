import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/velo_colors.dart';
import '../core/widgets/state_views.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/gamification/presentation/missions_and_league_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/social/presentation/friends_ranking_screen.dart';
import '../features/social/presentation/social_feed_screen.dart';
import '../features/tracker/presentation/tracker_screen.dart';

class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);
    return authAsync.when(
      loading: () => const Scaffold(body: Center(child: LoadingState(what: 'sesi akun'))),
      error: (e, _) => Scaffold(body: Center(child: ErrorState(what: 'sesi akun', error: e))),
      data: (auth) {
        if (auth.session == null) return const AuthScreen();
        final profileAsync = ref.watch(profileProvider);
        return profileAsync.when(
          loading: () => const Scaffold(body: Center(child: LoadingState(what: 'profil'))),
          error: (e, _) => Scaffold(
            body: Center(
              child: ErrorState(
                what: 'profil',
                error: e,
                onRetry: () => ref.invalidate(profileProvider),
              ),
            ),
          ),
          data: (profile) {
            if (profile == null || !profile.onboardingDone) {
              return const OnboardingScreen();
            }
            return const VeloShell();
          },
        );
      },
    );
  }
}

class VeloShell extends StatefulWidget {
  const VeloShell({super.key});

  @override
  State<VeloShell> createState() => _VeloShellState();
}

class _VeloShellState extends State<VeloShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onGoTrack: () => setState(() => _index = 2)),
      const SocialFeedScreen(),
      const TrackerScreen(),
      const MissionsAndShopScreen(),
      const FriendsRankingScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: VeloColors.paperWhite,
        indicatorColor: VeloColors.fog,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: VeloColors.emberOrange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.dynamic_feed_outlined),
            selectedIcon: Icon(Icons.dynamic_feed_rounded, color: VeloColors.emberOrange),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline_rounded),
            selectedIcon: Icon(Icons.play_circle_filled_rounded, color: VeloColors.emberOrange),
            label: 'Track',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded, color: VeloColors.plum),
            label: 'Misi',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard_rounded, color: VeloColors.iris),
            label: 'Rank',
          ),
        ],
      ),
    );
  }
}
