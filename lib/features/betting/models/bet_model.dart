enum BetStatus { active, won, lost }

class BetModel {
  final String? id;
  final String? eventId;
  final String? eventTitle;
  final String? teamId;
  final String? teamName;
  final int? stake;
  final double? odds;
  final int? potentialReward;
  final BetStatus? status;
  final DateTime? placedAt;
  final DateTime? settledAt;

  BetModel({
    this.id,
    this.eventId,
    this.eventTitle,
    this.teamId,
    this.teamName,
    this.stake,
    this.odds,
    this.potentialReward,
    this.status,
    this.placedAt,
    this.settledAt,
  });

  factory BetModel.fromMap(Map<String, dynamic> map) {
    return BetModel(
      id: map['id'] as String?,
      eventId: map['eventId'] as String?,
      eventTitle: map['eventTitle'] as String?,
      teamId: map['teamId'] as String?,
      teamName: map['teamName'] as String?,
      stake: map['stake'] as int?,
      odds: (map['odds'] as num?)?.toDouble(),
      potentialReward: map['potentialReward'] as int?,
      status: _parseStatus(map['status'] as String?),
      placedAt: map['placedAt'] != null
          ? DateTime.tryParse(map['placedAt'].toString())
          : null,
      settledAt: map['settledAt'] != null
          ? DateTime.tryParse(map['settledAt'].toString())
          : null,
    );
  }

  static BetStatus? _parseStatus(String? status) {
    if (status == null) return null;
    switch (status) {
      case 'active':
        return BetStatus.active;
      case 'won':
        return BetStatus.won;
      case 'lost':
        return BetStatus.lost;
      default:
        return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'eventId': eventId,
      'eventTitle': eventTitle,
      'teamId': teamId,
      'teamName': teamName,
      'stake': stake,
      'odds': odds,
      'potentialReward': potentialReward,
      'status': status?.name ?? 'active',
      'placedAt': placedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'settledAt': settledAt?.toIso8601String(),
    };
  }
}
