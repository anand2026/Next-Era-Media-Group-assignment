import 'package:cloud_firestore/cloud_firestore.dart';
import '../../events/models/event_model.dart';
import '../../teams/models/team_model.dart';
import '../../streams/models/stream_model.dart';

class HomeService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  Stream<List<EventModel>> getOngoingEvents() {
    return _firestore
        .collection('events')
        .where('status', isEqualTo: 'ongoing')
        .limit(10)
        .snapshots()
        .map((snapshot) {
          final events = snapshot.docs
              .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          events.sort((a, b) => (b.startTime ?? DateTime.now())
              .compareTo(a.startTime ?? DateTime.now()));
          return events;
        });
  }

  Stream<List<TeamModel>> getTrendingTeams() {
    return _firestore
        .collection('teams')
        .orderBy('followersCount', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TeamModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<StreamModel>> getLiveStreams() {
    return _firestore
        .collection('streams')
        .where('isLive', isEqualTo: true)
        .limit(5)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StreamModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<List<EventModel>> getUpcomingEvents() async {
    final snapshot = await _firestore
        .collection('events')
        .where('status', isEqualTo: 'upcoming')
        .limit(10)
        .get();
    final events = snapshot.docs
        .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    events.sort((a, b) => (a.startTime ?? DateTime.now())
        .compareTo(b.startTime ?? DateTime.now()));
    return events;
  }
}
