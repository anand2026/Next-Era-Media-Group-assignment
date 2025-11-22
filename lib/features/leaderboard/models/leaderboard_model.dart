class LeaderboardEntrySupporting {
  final int? rank;
  final String? id;
  final String? name;
  final String? photoUrl;
  final int? totalWins;
  final int? totalEarnings;

  LeaderboardEntrySupporting({
    this.rank,
    this.id,
    this.name,
    this.photoUrl,
    this.totalWins,
    this.totalEarnings,
  });

  factory LeaderboardEntrySupporting.fromMap(Map<String, dynamic> map, int rank) {
    return LeaderboardEntrySupporting(
      rank: rank,
      id: map['id'] as String?,
      name: map['name'] as String?,
      photoUrl: map['photoUrl'] as String?,
      totalWins: map['totalWins'] as int?,
      totalEarnings: map['totalEarnings'] as int?,
    );
  }
}

class TeamLeaderboardEntrySupporting {
  final int? rank;
  final String? id;
  final String? name;
  final String? logoUrl;
  final int? wins;
  final int? followers;
  final double? winRate;

  TeamLeaderboardEntrySupporting({
    this.rank,
    this.id,
    this.name,
    this.logoUrl,
    this.wins,
    this.followers,
    this.winRate,
  });

  factory TeamLeaderboardEntrySupporting.fromMap(Map<String, dynamic> map, int rank) {
    return TeamLeaderboardEntrySupporting(
      rank: rank,
      id: map['id'] as String?,
      name: map['name'] as String?,
      logoUrl: map['logoUrl'] as String?,
      wins: map['wins'] as int?,
      followers: map['followers'] as int?,
      winRate: (map['winRate'] as num?)?.toDouble(),
    );
  }
}
