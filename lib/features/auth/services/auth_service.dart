import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../../../core/services/mock_mode.dart';
import '../../../core/services/mock_data.dart';

class AuthService {
  // Lazy initialization to avoid Firebase errors in mock mode
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  GoogleSignIn? _googleSignIn;

  FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }

  FirebaseFirestore get firestore {
    _firestore ??= FirebaseFirestore.instance;
    return _firestore!;
  }

  GoogleSignIn get googleSignIn {
    _googleSignIn ??= GoogleSignIn();
    return _googleSignIn!;
  }

  User? get currentUser {
    if (MockMode.enabled) return null;
    return auth.currentUser;
  }

  Stream<User?> get authStateChanges {
    if (MockMode.enabled) return Stream.value(null);
    return auth.authStateChanges();
  }

  Future<UserModel?> signInWithEmail(String email, String password) async {
    if (MockMode.enabled) return MockData.currentUser;

    final credential = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      return await _getOrCreateUser(credential.user!);
    }
    return null;
  }

  Future<UserModel?> signUpWithEmail(String email, String password, String name) async {
    if (MockMode.enabled) return MockData.currentUser;

    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      await credential.user!.updateDisplayName(name);
      return await _createUserDocument(credential.user!, name);
    }
    return null;
  }

  Future<UserModel?> signInWithGoogle() async {
    if (MockMode.enabled) return MockData.currentUser;

    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await auth.signInWithCredential(credential);
    if (userCredential.user != null) {
      return await _getOrCreateUser(userCredential.user!);
    }
    return null;
  }

  Future<void> signOut() async {
    if (MockMode.enabled) return;
    await googleSignIn.signOut();
    await auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    if (MockMode.enabled) return;
    await auth.sendPasswordResetEmail(email: email);
  }

  Future<UserModel?> getCurrentUserData() async {
    if (MockMode.enabled) return MockData.currentUser;
    if (currentUser == null) return null;
    final doc = await firestore.collection('users').doc(currentUser!.uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return null;
  }

  Future<void> updateSeenOnboarding(String uid) async {
    if (MockMode.enabled) return;
    await firestore.collection('users').doc(uid).update({
      'seenOnboarding': true,
    });
  }





  // ===== SUPPORTIVE FUNCTIONS =====





  Future<UserModel> _getOrCreateUser(User user) async {
    final doc = await firestore.collection('users').doc(user.uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }
    return await _createUserDocument(user, user.displayName);
  }

  Future<UserModel> _createUserDocument(User user, String? name) async {
    final userModel = UserModel(
      id: user.uid,
      email: user.email,
      displayName: name ?? user.displayName ?? 'User',
      photoUrl: user.photoURL,
      credits: 1000,
      following: [],
      seenOnboarding: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await firestore.collection('users').doc(user.uid).set(userModel.toMap());
    return userModel;
  }
}
