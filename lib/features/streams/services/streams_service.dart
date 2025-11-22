import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/stream_model.dart';

class StreamsService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  Stream<List<StreamModel>> getAllStreams() {
    return _firestore
        .collection('streams')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StreamModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<StreamModel>> getLiveStreams() {
    return _firestore
        .collection('streams')
        .where('isLive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StreamModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Stream<List<StreamModel>> getUpcomingStreams() {
    return _firestore
        .collection('streams')
        .where('isLive', isEqualTo: false)
        .limit(20)
        .snapshots()
        .map((snapshot) {
          final now = DateTime.now();
          final streams = snapshot.docs
              .map((doc) => StreamModel.fromMap({...doc.data(), 'id': doc.id}))
              .where((s) => s.scheduledTime != null && s.scheduledTime!.isAfter(now))
              .toList();
          streams.sort((a, b) => (a.scheduledTime ?? now).compareTo(b.scheduledTime ?? now));
          return streams;
        });
  }

  Stream<StreamModel?> getStreamById(String streamId) {
    return _firestore
        .collection('streams')
        .doc(streamId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return StreamModel.fromMap({...doc.data()!, 'id': doc.id});
      }
      return null;
    });
  }

  Stream<List<StreamModel>> getTeamStreams(String teamId) {
    return _firestore
        .collection('streams')
        .where('teamId', isEqualTo: teamId)
        .limit(20)
        .snapshots()
        .map((snapshot) {
          final streams = snapshot.docs
              .map((doc) => StreamModel.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          streams.sort((a, b) => (b.createdAt ?? DateTime.now())
              .compareTo(a.createdAt ?? DateTime.now()));
          return streams;
        });
  }

  Stream<List<ChatMessage>> getStreamChat(String streamId) {
    return _firestore
        .collection('streams')
        .doc(streamId)
        .collection('chat')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<void> sendChatMessage(String streamId, ChatMessage message) async {
    await _firestore
        .collection('streams')
        .doc(streamId)
        .collection('chat')
        .add(message.toMap());
  }

  Future<void> incrementViewerCount(String streamId) async {
    await _firestore.collection('streams').doc(streamId).update({
      'viewerCount': FieldValue.increment(1),
    });
  }

  Future<void> decrementViewerCount(String streamId) async {
    await _firestore.collection('streams').doc(streamId).update({
      'viewerCount': FieldValue.increment(-1),
    });
  }
}
