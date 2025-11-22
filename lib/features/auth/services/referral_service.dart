import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReferralService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> generateReferralCode(String userId) async {
    final code = _generateRandomCode();

    await _firestore.collection('users').doc(userId).update({
      'referralCode': code,
    });

    return code;
  }

  Future<Map<String, dynamic>?> applyReferralCode(
    String userId,
    String referralCode,
  ) async {
    final referrerQuery = await _firestore
        .collection('users')
        .where('referralCode', isEqualTo: referralCode)
        .limit(1)
        .get();

    if (referrerQuery.docs.isEmpty) {
      throw Exception('Invalid referral code');
    }

    final referrerDoc = referrerQuery.docs.first;
    final referrerId = referrerDoc.id;

    if (referrerId == userId) {
      throw Exception('Cannot use your own referral code');
    }

    final userDoc = await _firestore.collection('users').doc(userId).get();
    final userData = userDoc.data();

    if (userData?['referredBy'] != null) {
      throw Exception('You have already used a referral code');
    }

    const referralReward = 200;
    const referrerReward = 300;

    await _firestore.collection('users').doc(userId).update({
      'referredBy': referrerId,
      'credits': FieldValue.increment(referralReward),
    });

    await _firestore.collection('users').doc(referrerId).update({
      'totalReferrals': FieldValue.increment(1),
      'credits': FieldValue.increment(referrerReward),
    });

    return {
      'referralReward': referralReward,
      'referrerReward': referrerReward,
      'referrerName': referrerDoc.data()['displayName'] ?? 'User',
    };
  }

  String _generateRandomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(8, (index) => chars[random.nextInt(chars.length)])
        .join();
  }
}
