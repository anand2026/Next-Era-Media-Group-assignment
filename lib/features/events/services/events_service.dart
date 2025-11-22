import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventsService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  Stream<List<EventModel>> getAllEvents() {
    return _firestore
        .collection('events')
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<EventModel>> getOngoingEvents() {
    return _firestore
        .collection('events')
        .where('status', isEqualTo: 'ongoing')
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<EventModel>> getUpcomingEvents() {
    return _firestore
        .collection('events')
        .where('status', isEqualTo: 'upcoming')
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<EventModel?> getEventById(String eventId) {
    return _firestore
        .collection('events')
        .doc(eventId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return EventModel.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    });
  }

  Stream<List<EventModel>> getTeamEvents(String teamId) {
    return _firestore
        .collection('events')
        .where('teamAId', isEqualTo: teamId)
        .orderBy('startTime', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EventModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }
}
