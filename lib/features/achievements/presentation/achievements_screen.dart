import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../services/achievements_provider.dart';
import '../models/achievement_model.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final achievements = ref.watch(allAchievementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Unlocked'),
            Tab(text: 'Locked'),
          ],
          indicatorColor: AppTheme.primary,
          labelColor: AppTheme.textPrimary,
          unselectedLabelColor: AppTheme.textSecondary,
        ),
      ),
      body: achievements.when(
        data: (allAchievements) {
          final unlocked = allAchievements.where((a) => a.isUnlocked == true).toList();
          final locked = allAchievements.where((a) => a.isUnlocked != true).toList();

          return Column(
            children: [
              // Stats Header
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppTheme.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.surfaceLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Unlocked',
                      '${unlocked.length}',
                      AppTheme.success,
                      Icons.check_circle,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: AppTheme.surfaceLight,
                    ),
                    _buildStatItem(
                      'Locked',
                      '${locked.length}',
                      AppTheme.textMuted,
                      Icons.lock,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: AppTheme.surfaceLight,
                    ),
                    _buildStatItem(
                      'Progress',
                      '${((unlocked.length / allAchievements.length) * 100).round()}%',
                      AppTheme.primary,
                      Icons.trending_up,
                    ),
                  ],
                ),
              ),

              // Tab View
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAchievementGrid(unlocked, true),
                    _buildAchievementGrid(locked, false),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(
          child: Text(
            'Failed to load achievements',
            style: TextStyle(color: AppTheme.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementGrid(List<AchievementModel> achievements, bool isUnlocked) {
    if (achievements.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUnlocked ? Icons.emoji_events : Icons.lock_outline,
              size: 64,
              color: AppTheme.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              isUnlocked
                  ? 'No achievements unlocked yet'
                  : 'All achievements unlocked!',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        return _buildAchievementCard(achievements[index]);
      },
    );
  }

  Widget _buildAchievementCard(AchievementModel achievement) {
    final isUnlocked = achievement.isUnlocked == true;

    return GestureDetector(
      onTap: () => _showAchievementDetails(achievement),
      child: Container(
        decoration: BoxDecoration(
          gradient: isUnlocked ? AppTheme.cardGradient : null,
          color: isUnlocked ? null : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnlocked ? AppTheme.primary.withValues(alpha: 0.5) : AppTheme.surfaceLight,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon/Badge
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: isUnlocked ? AppTheme.goldGradient : null,
                      color: isUnlocked ? null : AppTheme.surfaceLight,
                    ),
                    child: Icon(
                      isUnlocked ? Icons.emoji_events : Icons.lock,
                      size: 32,
                      color: isUnlocked ? Colors.white : AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    achievement.title ?? 'Achievement',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isUnlocked ? AppTheme.textPrimary : AppTheme.textMuted,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Progress or Reward
                  if (!isUnlocked && achievement.currentProgress != null)
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: achievement.progressPercentage,
                          backgroundColor: AppTheme.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${achievement.currentProgress}/${achievement.requiredValue}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    )
                  else if (isUnlocked && achievement.rewardCredits != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '+${achievement.rewardCredits} credits',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Unlocked badge
            if (isUnlocked)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppTheme.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAchievementDetails(AchievementModel achievement) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: achievement.isUnlocked == true
                    ? AppTheme.goldGradient
                    : null,
                color: achievement.isUnlocked != true
                    ? AppTheme.surfaceLight
                    : null,
              ),
              child: Icon(
                achievement.isUnlocked == true ? Icons.emoji_events : Icons.lock,
                size: 50,
                color: achievement.isUnlocked == true ? Colors.white : AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              achievement.title ?? 'Achievement',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              achievement.description ?? 'No description',
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (achievement.isUnlocked == true)
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: AppTheme.success),
                      const SizedBox(width: 8),
                      Text(
                        'Unlocked ${achievement.unlockedAt != null ? DateFormat('MMM dd, yyyy').format(achievement.unlockedAt!) : ''}',
                        style: const TextStyle(color: AppTheme.success),
                      ),
                    ],
                  ),
                  if (achievement.rewardCredits != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Reward: +${achievement.rewardCredits} credits',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              )
            else
              Column(
                children: [
                  LinearProgressIndicator(
                    value: achievement.progressPercentage,
                    backgroundColor: AppTheme.surfaceLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Progress: ${achievement.currentProgress}/${achievement.requiredValue}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Reward: +${achievement.rewardCredits ?? 0} credits',
                    style: const TextStyle(color: AppTheme.primary),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
