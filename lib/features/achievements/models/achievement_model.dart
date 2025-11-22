class AchievementModel {
  final String? id;
  final String? title;
  final String? description;
  final String? iconAsset;
  final int? requiredValue;
  final String? category;
  final int? rewardCredits;
  final bool? isUnlocked;
  final DateTime? unlockedAt;
  final int? currentProgress;

  AchievementModel({
    this.id,
    this.title,
    this.description,
    this.iconAsset,
    this.requiredValue,
    this.category,
    this.rewardCredits,
    this.isUnlocked,
    this.unlockedAt,
    this.currentProgress,
  });

  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      id: map['id'] as String?,
      title: map['title'] as String?,
      description: map['description'] as String?,
      iconAsset: map['iconAsset'] as String?,
      requiredValue: map['requiredValue'] as int?,
      category: map['category'] as String?,
      rewardCredits: map['rewardCredits'] as int?,
      isUnlocked: map['isUnlocked'] as bool?,
      unlockedAt: map['unlockedAt'] != null
          ? DateTime.tryParse(map['unlockedAt'].toString())
          : null,
      currentProgress: map['currentProgress'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconAsset': iconAsset,
      'requiredValue': requiredValue,
      'category': category,
      'rewardCredits': rewardCredits,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'currentProgress': currentProgress,
    };
  }

  double get progressPercentage {
    if (requiredValue == null || requiredValue == 0) return 0.0;
    return ((currentProgress ?? 0) / requiredValue!).clamp(0.0, 1.0);
  }
}
