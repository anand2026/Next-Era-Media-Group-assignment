import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../auth/models/user_model.dart';

class WalletService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseAuth? _authInstance;

  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  FirebaseAuth get _auth {
    _authInstance ??= FirebaseAuth.instance;
    return _authInstance!;
  }

  String? get currentUserId => _auth.currentUser?.uid;

  Stream<int> getCreditsStream() {
    if (currentUserId == null) {
      return Stream.value(1000);
    }

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .snapshots()
        .map((doc) => (doc.data()?['credits'] as int?) ?? 1000);
  }

  Future<void> addCredits(int amount) async {
    if (currentUserId == null) return;

    await _firestore.collection('users').doc(currentUserId).update({
      'credits': FieldValue.increment(amount),
    });
  }

  Future<void> deductCredits(int amount) async {
    if (currentUserId == null) return;

    await _firestore.collection('users').doc(currentUserId).update({
      'credits': FieldValue.increment(-amount),
    });
  }

  Stream<UserModel?> getUserStream() {
    if (currentUserId == null) {
      return Stream.value(null);
    }

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return UserModel.fromMap({...doc.data()!, 'id': doc.id});
          }
          return null;
        });
  }





  // ===== SUPPORTIVE FUNCTIONS =====
}
