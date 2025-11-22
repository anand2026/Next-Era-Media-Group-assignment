import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../models/bet_model.dart';

class BettingService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseFirestore? _firestoreInstance;
  FirebaseAuth? _authInstance;
  final Uuid _uuid = const Uuid();

  FirebaseFirestore get _firestore {
    _firestoreInstance ??= FirebaseFirestore.instance;
    return _firestoreInstance!;
  }

  FirebaseAuth get _auth {
    _authInstance ??= FirebaseAuth.instance;
    return _authInstance!;
  }

  String? get currentUserId => _auth.currentUser?.uid;

  Future<BetModel> placeBet({
    required String eventId,
    required String eventTitle,
    required String teamId,
    required String teamName,
    required int stake,
    required double odds,
    required int potentialReward,
  }) async {
    if (currentUserId == null) {
      throw Exception('User not authenticated');
    }

    final betId = _uuid.v4();
    final bet = BetModel(
      id: betId,
      eventId: eventId,
      eventTitle: eventTitle,
      teamId: teamId,
      teamName: teamName,
      stake: stake,
      odds: odds,
      potentialReward: potentialReward,
      status: BetStatus.active,
      placedAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('bets')
        .doc(betId)
        .set(bet.toMap());

    // Update event bet count
    await _firestore.collection('events').doc(eventId).update({
      'totalBets': FieldValue.increment(1),
    });

    return bet;
  }

  Stream<List<BetModel>> getUserBets() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('bets')
        .orderBy('placedAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BetModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList());
  }

  Future<List<BetModel>> getActiveBets() async {
    if (currentUserId == null) return [];

    final snapshot = await _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('bets')
        .where('status', isEqualTo: 'active')
        .orderBy('placedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => BetModel.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<void> settleBet({
    required String betId,
    required bool isWinner,
    required int reward,
  }) async {
    if (currentUserId == null) return;

    final batch = _firestore.batch();

    // Update bet status
    final betRef = _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('bets')
        .doc(betId);

    batch.update(betRef, {
      'status': isWinner ? 'won' : 'lost',
      'settledAt': DateTime.now().toIso8601String(),
    });

    // If winner, add credits (no loss mechanic - don't deduct on loss)
    if (isWinner) {
      final userRef = _firestore.collection('users').doc(currentUserId);
      batch.update(userRef, {
        'credits': FieldValue.increment(reward),
      });
    }

    await batch.commit();
  }





  // ===== SUPPORTIVE FUNCTIONS =====
}
