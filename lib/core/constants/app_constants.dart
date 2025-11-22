class AppConstants {
  static const String appName = 'Next Era Betting';
  static const int initialCredits = 1000;
  static const int minBetAmount = 10;
  static const int maxBetAmount = 500;
  static const double defaultOdds = 1.5;

  // SharedPreferences Keys
  static const String keyFirstLaunch = 'first_launch';
  static const String keySeenOnboarding = 'seen_onboarding';
  static const String keyUserId = 'user_id';
  static const String keyDarkMode = 'dark_mode';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String teamsCollection = 'teams';
  static const String eventsCollection = 'events';
  static const String streamsCollection = 'streams';
  static const String betsCollection = 'bets';
  static const String notificationsCollection = 'notifications';
  static const String leaderboardCollection = 'leaderboards';
  static const String chatCollection = 'chat';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}
