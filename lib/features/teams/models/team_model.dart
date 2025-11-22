class TeamModel {
  final String? id;
  final String? name;
  final String? logoUrl;
  final String? bannerUrl;
  final String? category;
  final String? description;
  final int? followersCount;
  final int? wins;
  final int? losses;
  final double? winRate;
  final DateTime? createdAt;

  TeamModel({
    this.id,
    this.name,
    this.logoUrl,
    this.bannerUrl,
    this.category,
    this.description,
    this.followersCount,
    this.wins,
    this.losses,
    this.winRate,
    this.createdAt,
  });

  factory TeamModel.fromMap(Map<String, dynamic> map) {
    return TeamModel(
      id: map['id'] as String?,
      name: map['name'] as String?,
      logoUrl: map['logoUrl'] as String?,
      bannerUrl: map['bannerUrl'] as String?,
      category: map['category'] as String?,
      description: map['description'] as String?,
      followersCount: map['followersCount'] as int?,
      wins: map['wins'] as int?,
      losses: map['losses'] as int?,
      winRate: (map['winRate'] as num?)?.toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'category': category,
      'description': description,
      'followersCount': followersCount ?? 0,
      'wins': wins ?? 0,
      'losses': losses ?? 0,
      'winRate': winRate ?? 0.0,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  TeamModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? bannerUrl,
    String? category,
    String? description,
    int? followersCount,
    int? wins,
    int? losses,
    double? winRate,
    DateTime? createdAt,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      category: category ?? this.category,
      description: description ?? this.description,
      followersCount: followersCount ?? this.followersCount,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      winRate: winRate ?? this.winRate,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
