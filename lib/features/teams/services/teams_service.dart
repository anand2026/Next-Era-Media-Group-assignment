import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/team_model.dart';
import '../../../core/services/notification_service.dart';

class TeamsService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  Stream<List<TeamModel>> getAllTeams() {
    return _firestore
        .collection('teams')
        .orderBy('followersCount', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeamModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<TeamModel?> getTeamById(String teamId) {
    return _firestore
        .collection('teams')
        .doc(teamId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return TeamModel.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    });
  }

  Future<List<TeamModel>> searchTeams(String query) async {
    final snapshot = await _firestore
        .collection('teams')
        .orderBy('name')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => TeamModel.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> followTeam(String userId, String teamId) async {
    final batch = _firestore.batch();

    // Add to user's following list
    batch.update(
      _firestore.collection('users').doc(userId),
      {'following': FieldValue.arrayUnion([teamId])},
    );

    // Increment team's followers count
    batch.update(
      _firestore.collection('teams').doc(teamId),
      {'followersCount': FieldValue.increment(1)},
    );

    await batch.commit();

    // Subscribe to team notifications via FCM
    await NotificationService().subscribeToTeam(teamId);
  }

  Future<void> unfollowTeam(String userId, String teamId) async {
    final batch = _firestore.batch();

    // Remove from user's following list
    batch.update(
      _firestore.collection('users').doc(userId),
      {'following': FieldValue.arrayRemove([teamId])},
    );

    // Decrement team's followers count
    batch.update(
      _firestore.collection('teams').doc(teamId),
      {'followersCount': FieldValue.increment(-1)},
    );

    await batch.commit();

    // Unsubscribe from team notifications via FCM
    await NotificationService().unsubscribeFromTeam(teamId);
  }

  Future<bool> isFollowing(String userId, String teamId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      final following = (doc.data()?['following'] as List<dynamic>?) ?? [];
      return following.contains(teamId);
    }
    return false;
  }
}
