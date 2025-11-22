import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/home/presentation/main_shell.dart';
import '../features/teams/presentation/teams_list_screen.dart';
import '../features/teams/presentation/team_profile_screen.dart';
import '../features/streams/presentation/streams_list_screen.dart';
import '../features/streams/presentation/stream_player_screen.dart';
import '../features/events/presentation/event_details_screen.dart';
import '../features/wallet/presentation/wallet_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/leaderboard/presentation/leaderboard_screen.dart';
import '../features/achievements/presentation/achievements_screen.dart';
import '../features/betting/presentation/betting_history_screen.dart';
import '../features/auth/presentation/invite_friends_screen.dart';

class AppRouteEndpoints {
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String home = '/';
  static const String teams = '/teams';
  static const String teamProfile = '/teams/:teamId';
  static const String streams = '/streams';
  static const String streamPlayer = '/streams/:streamId';
  static const String events = '/events/:eventId';
  static const String wallet = '/wallet';
  static const String notifications = '/notifications';
  static const String leaderboard = '/leaderboard';
  static const String achievements = '/achievements';
  static const String bettingHistory = '/betting-history';
  static const String inviteFriends = '/invite-friends';
}

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  static GoRouter router({required bool isFirstLaunch, required bool isLoggedIn}) {
    String initialLocation;
    if (isFirstLaunch) {
      initialLocation = AppRouteEndpoints.onboarding;
    } else if (!isLoggedIn) {
      initialLocation = AppRouteEndpoints.auth;
    } else {
      initialLocation = AppRouteEndpoints.home;
    }

    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: AppRouteEndpoints.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRouteEndpoints.auth,
          builder: (context, state) => const AuthScreen(),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: AppRouteEndpoints.home,
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRouteEndpoints.teams,
              builder: (context, state) => const TeamsListScreen(),
            ),
            GoRoute(
              path: AppRouteEndpoints.streams,
              builder: (context, state) => const StreamsListScreen(),
            ),
            GoRoute(
              path: AppRouteEndpoints.wallet,
              builder: (context, state) => const WalletScreen(),
            ),
            GoRoute(
              path: AppRouteEndpoints.leaderboard,
              builder: (context, state) => const LeaderboardScreen(),
            ),
            GoRoute(
              path: AppRouteEndpoints.achievements,
              builder: (context, state) => const AchievementsScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRouteEndpoints.teamProfile,
          builder: (context, state) => TeamProfileScreen(
            teamId: state.pathParameters['teamId']!,
          ),
        ),
        GoRoute(
          path: AppRouteEndpoints.streamPlayer,
          builder: (context, state) => StreamPlayerScreen(
            streamId: state.pathParameters['streamId']!,
          ),
        ),
        GoRoute(
          path: AppRouteEndpoints.events,
          builder: (context, state) => EventDetailsScreen(
            eventId: state.pathParameters['eventId']!,
          ),
        ),
        GoRoute(
          path: AppRouteEndpoints.notifications,
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: AppRouteEndpoints.bettingHistory,
          builder: (context, state) => const BettingHistoryScreen(),
        ),
        GoRoute(
          path: AppRouteEndpoints.inviteFriends,
          builder: (context, state) => const InviteFriendsScreen(),
        ),
      ],
    );
  }
}
