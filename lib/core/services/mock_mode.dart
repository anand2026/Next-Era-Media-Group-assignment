/// Global flag to indicate if the app is running in mock mode
/// (without Firebase connection)
class MockMode {
  static bool enabled = false;

  /// Mock user data for testing
  static const mockUserId = 'mock_user_123';
  static const mockUserEmail = 'demo@nextера.com';
  static const mockUserName = 'Demo User';
  static const mockUserCredits = 5000;
}
