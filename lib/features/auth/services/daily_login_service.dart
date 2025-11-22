import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class DailyLoginRewardSupporting {
  final int day;
  final int credits;
  final String message;

  DailyLoginRewardSupporting({
    required this.day,
    required this.credits,
    required this.message,
  });
}

class DailyLoginService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<DailyLoginRewardSupporting> get rewardTiers => [
        DailyLoginRewardSupporting(day: 1, credits: 50, message: 'Welcome back!'),
        DailyLoginRewardSupporting(day: 2, credits: 75, message: '2 days streak!'),
        DailyLoginRewardSupporting(day: 3, credits: 100, message: '3 days streak!'),
        DailyLoginRewardSupporting(day: 4, credits: 125, message: '4 days streak!'),
        DailyLoginRewardSupporting(day: 5, credits: 150, message: '5 days streak!'),
        DailyLoginRewardSupporting(day: 6, credits: 175, message: '6 days streak!'),
        DailyLoginRewardSupporting(day: 7, credits: 250, message: 'Week complete!'),
      ];

  Future<Map<String, dynamic>?> checkAndRewardDailyLogin(String userId) async {
    final userDoc = await _firestore.collection('users').doc(userId).get();

    if (!userDoc.exists) {
      return null;
    }

    final userData = userDoc.data()!;
    final user = UserModel.fromMap(userData);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastLogin = user.lastLoginDate != null
        ? DateTime(
            user.lastLoginDate!.year,
            user.lastLoginDate!.month,
            user.lastLoginDate!.day,
          )
        : null;

    if (lastLogin != null && lastLogin == today) {
      return null;
    }

    int newStreak = 1;
    bool isConsecutive = false;

    if (lastLogin != null) {
      final daysDifference = today.difference(lastLogin).inDays;

      if (daysDifference == 1) {
        newStreak = (user.loginStreak ?? 0) + 1;
        isConsecutive = true;
      } else if (daysDifference > 1) {
        newStreak = 1;
      }
    }

    final rewardIndex = (newStreak - 1) % rewardTiers.length;
    final reward = rewardTiers[rewardIndex];

    await _firestore.collection('users').doc(userId).update({
      'lastLoginDate': now.toIso8601String(),
      'loginStreak': newStreak,
      'totalLogins': FieldValue.increment(1),
      'credits': FieldValue.increment(reward.credits),
    });

    return {
      'streak': newStreak,
      'credits': reward.credits,
      'message': reward.message,
      'isConsecutive': isConsecutive,
    };
  }

  int getRewardForStreak(int streak) {
    final index = (streak - 1) % rewardTiers.length;
    return rewardTiers[index].credits;
  }
}
