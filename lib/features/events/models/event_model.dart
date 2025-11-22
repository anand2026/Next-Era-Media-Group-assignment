enum EventStatus { upcoming, ongoing, completed }

class EventModel {
  final String? id;
  final String? title;
  final String? description;
  final String? bannerUrl;
  final String? teamAId;
  final String? teamBId;
  final String? teamAName;
  final String? teamBName;
  final String? teamALogo;
  final String? teamBLogo;
  final EventStatus? status;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? winnerId;
  final double? oddsTeamA;
  final double? oddsTeamB;
  final int? totalBets;
  final DateTime? createdAt;

  EventModel({
    this.id,
    this.title,
    this.description,
    this.bannerUrl,
    this.teamAId,
    this.teamBId,
    this.teamAName,
    this.teamBName,
    this.teamALogo,
    this.teamBLogo,
    this.status,
    this.startTime,
    this.endTime,
    this.winnerId,
    this.oddsTeamA,
    this.oddsTeamB,
    this.totalBets,
    this.createdAt,
  });

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] as String?,
      title: map['title'] as String?,
      description: map['description'] as String?,
      bannerUrl: map['bannerUrl'] as String?,
      teamAId: map['teamAId'] as String?,
      teamBId: map['teamBId'] as String?,
      teamAName: map['teamAName'] as String?,
      teamBName: map['teamBName'] as String?,
      teamALogo: map['teamALogo'] as String?,
      teamBLogo: map['teamBLogo'] as String?,
      status: _parseStatus(map['status'] as String?),
      startTime: map['startTime'] != null
          ? DateTime.tryParse(map['startTime'].toString())
          : null,
      endTime: map['endTime'] != null
          ? DateTime.tryParse(map['endTime'].toString())
          : null,
      winnerId: map['winnerId'] as String?,
      oddsTeamA: (map['oddsTeamA'] as num?)?.toDouble(),
      oddsTeamB: (map['oddsTeamB'] as num?)?.toDouble(),
      totalBets: map['totalBets'] as int?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  static EventStatus? _parseStatus(String? status) {
    if (status == null) return null;
    switch (status) {
      case 'upcoming':
        return EventStatus.upcoming;
      case 'ongoing':
        return EventStatus.ongoing;
      case 'completed':
        return EventStatus.completed;
      default:
        return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'bannerUrl': bannerUrl,
      'teamAId': teamAId,
      'teamBId': teamBId,
      'teamAName': teamAName,
      'teamBName': teamBName,
      'teamALogo': teamALogo,
      'teamBLogo': teamBLogo,
      'status': status?.name,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'winnerId': winnerId,
      'oddsTeamA': oddsTeamA ?? 1.5,
      'oddsTeamB': oddsTeamB ?? 1.5,
      'totalBets': totalBets ?? 0,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
