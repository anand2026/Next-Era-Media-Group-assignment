import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'daily_login_service.dart';

final dailyLoginServiceProvider = Provider<DailyLoginService>((ref) {
  return DailyLoginService();
});

final dailyLoginRewardProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, userId) async {
  final service = ref.read(dailyLoginServiceProvider);
  return await service.checkAndRewardDailyLogin(userId);
});
