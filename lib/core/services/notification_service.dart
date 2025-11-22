import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Background message handler - must be top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.notification?.title}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _fcmToken;

  String? get fcmToken => _fcmToken;

  /// Initialize FCM and request permissions
  Future<void> initialize() async {
    await _requestPermission();
    await _getToken();
    _setupMessageHandlers();
  }

  /// Request notification permissions
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    debugPrint('Notification permission: ${settings.authorizationStatus}');
  }

  /// Get FCM token for this device
  Future<String?> _getToken() async {
    _fcmToken = await _messaging.getToken();
    debugPrint('FCM Token: $_fcmToken');

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((token) {
      _fcmToken = token;
      debugPrint('FCM Token refreshed: $token');
    });

    return _fcmToken;
  }

  /// Setup message handlers for foreground and background
  void _setupMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle when app is opened from notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from terminated state
    _checkInitialMessage();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message: ${message.notification?.title}');
    debugPrint('Message data: ${message.data}');

    // You can show a local notification here or update UI
    if (message.notification != null) {
      _onNotificationReceived?.call(
        message.notification!.title ?? '',
        message.notification!.body ?? '',
        message.data,
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.notification?.title}');
    _onNotificationTapped?.call(message.data);
  }

  Future<void> _checkInitialMessage() async {
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App opened from terminated: ${initialMessage.notification?.title}');
      _onNotificationTapped?.call(initialMessage.data);
    }
  }

  // Callbacks for UI integration
  Function(String title, String body, Map<String, dynamic> data)? _onNotificationReceived;
  Function(Map<String, dynamic> data)? _onNotificationTapped;

  void setOnNotificationReceived(Function(String, String, Map<String, dynamic>) callback) {
    _onNotificationReceived = callback;
  }

  void setOnNotificationTapped(Function(Map<String, dynamic>) callback) {
    _onNotificationTapped = callback;
  }




  // ===== SUPPORTIVE FUNCTIONS ==========================================================================================




  /// Subscribe to a topic (e.g., team updates, live streams)
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    debugPrint('Subscribed to topic: $topic');
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    debugPrint('Unsubscribed from topic: $topic');
  }

  /// Subscribe to team updates
  Future<void> subscribeToTeam(String teamId) async {
    await subscribeToTopic('team_$teamId');
  }

  /// Unsubscribe from team updates
  Future<void> unsubscribeFromTeam(String teamId) async {
    await unsubscribeFromTopic('team_$teamId');
  }

  /// Subscribe to live stream notifications
  Future<void> subscribeToLiveStreams() async {
    await subscribeToTopic('live_streams');
  }

  /// Unsubscribe from live stream notifications
  Future<void> unsubscribeFromLiveStreams() async {
    await unsubscribeFromTopic('live_streams');
  }
}
