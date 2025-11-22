import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'achievements_service.dart';
import '../models/achievement_model.dart';

final achievementsServiceProvider = Provider<AchievementsService>((ref) {
  return AchievementsService();
});

final allAchievementsProvider = FutureProvider<List<AchievementModel>>((ref) async {
  final service = ref.read(achievementsServiceProvider);
  return await service.getAllAchievements();
});

final unlockedAchievementsProvider = FutureProvider<List<AchievementModel>>((ref) async {
  final achievements = await ref.watch(allAchievementsProvider.future);
  return achievements.where((a) => a.isUnlocked == true).toList();
});

final lockedAchievementsProvider = FutureProvider<List<AchievementModel>>((ref) async {
  final achievements = await ref.watch(allAchievementsProvider.future);
  return achievements.where((a) => a.isUnlocked != true).toList();
});
