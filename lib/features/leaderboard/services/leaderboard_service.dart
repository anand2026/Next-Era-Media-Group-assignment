import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/leaderboard_model.dart';

class LeaderboardService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  Future<List<LeaderboardEntrySupporting>> getTopUsers({int limit = 20}) async {
    final snapshot = await _firestore
        .collection('leaderboard_users')
        .orderBy('totalEarnings', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.asMap().entries.map((entry) {
      final index = entry.key;
      final doc = entry.value;
      final data = doc.data();

      return LeaderboardEntrySupporting(
        rank: index + 1,
        id: doc.id,
        name: data['name'] as String?,
        photoUrl: data['photoUrl'] as String?,
        totalWins: data['totalWins'] as int? ?? 0,
        totalEarnings: data['totalEarnings'] as int? ?? 0,
      );
    }).toList();
  }

  Future<List<TeamLeaderboardEntrySupporting>> getTopTeams({int limit = 20}) async {
    final snapshot = await _firestore
        .collection('teams')
        .orderBy('wins', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.asMap().entries.map((entry) {
      final index = entry.key;
      final doc = entry.value;
      final data = doc.data();

      return TeamLeaderboardEntrySupporting(
        rank: index + 1,
        id: doc.id,
        name: data['name'] as String?,
        logoUrl: data['logoUrl'] as String?,
        wins: data['wins'] as int? ?? 0,
        followers: data['followersCount'] as int? ?? 0,
        winRate: (data['winRate'] as num?)?.toDouble() ?? 0.0,
      );
    }).toList();
  }

  Stream<List<LeaderboardEntrySupporting>> getTopUsersStream({int limit = 20}) {
    return _firestore
        .collection('leaderboard_users')
        .orderBy('totalEarnings', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.asMap().entries.map((entry) {
            final index = entry.key;
            final doc = entry.value;
            final data = doc.data();

            return LeaderboardEntrySupporting(
              rank: index + 1,
              id: doc.id,
              name: data['name'] as String?,
              photoUrl: data['photoUrl'] as String?,
              totalWins: data['totalWins'] as int? ?? 0,
              totalEarnings: data['totalEarnings'] as int? ?? 0,
            );
          }).toList();
        });
  }

  Stream<List<TeamLeaderboardEntrySupporting>> getTopTeamsStream({int limit = 20}) {
    return _firestore
        .collection('teams')
        .orderBy('wins', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.asMap().entries.map((entry) {
            final index = entry.key;
            final doc = entry.value;
            final data = doc.data();

            return TeamLeaderboardEntrySupporting(
              rank: index + 1,
              id: doc.id,
              name: data['name'] as String?,
              logoUrl: data['logoUrl'] as String?,
              wins: data['wins'] as int? ?? 0,
              followers: data['followersCount'] as int? ?? 0,
              winRate: (data['winRate'] as num?)?.toDouble() ?? 0.0,
            );
          }).toList();
        });
  }





  // ===== SUPPORTIVE FUNCTIONS =====
}
