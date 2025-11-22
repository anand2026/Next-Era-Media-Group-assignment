import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'app/theme.dart';
import 'app/theme_provider.dart';
import 'app/routes.dart';
import 'core/constants/app_constants.dart';
import 'core/services/mock_mode.dart';
import 'core/services/seed_data_service.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Firebase
  await Firebase.initializeApp();

  // Setup FCM background handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize FCM notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Subscribe to live streams by default
  await notificationService.subscribeToLiveStreams();
  debugPrint('FCM Push Notifications initialized');

  // Firebase is now configured - disable mock mode
  MockMode.enabled = false;
  debugPrint('Running with Firebase - Real authentication enabled');

  // Seed sample data if needed
  final seedService = SeedDataService();
  await seedService.seedIfNeeded();
  debugPrint('Data seeding check completed');

  // Check first launch
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool(AppConstants.keySeenOnboarding) != true;

  runApp(
    ProviderScope(
      child: NextEraBettingApp(isFirstLaunch: isFirstLaunch),
    ),
  );
}

class NextEraBettingApp extends ConsumerWidget {
  final bool isFirstLaunch;

  const NextEraBettingApp({
    super.key,
    required this.isFirstLaunch,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: AppRouter.router(
        isFirstLaunch: isFirstLaunch,
        isLoggedIn: false, // User needs to login with Firebase
      ),
    );
  }
}
