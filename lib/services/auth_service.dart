import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../core/constants/app_constants.dart';

class AuthService {
  AuthService({required this.firebaseEnabled});

  final bool firebaseEnabled;

  firebase_auth.User? get firebaseUser =>
      firebaseEnabled ? firebase_auth.FirebaseAuth.instance.currentUser : null;

  String get currentUid => firebaseUser?.uid ?? 'local_guest';
  String get displayName =>
      firebaseUser?.displayName ?? AppConstants.defaultDisplayName;

  Future<void> ensureSignedIn() async {
    if (!firebaseEnabled) {
      return;
    }

    try {
      final auth = firebase_auth.FirebaseAuth.instance;
      final userCredential = auth.currentUser == null
          ? await auth.signInAnonymously()
          : null;
      final user = userCredential?.user ?? auth.currentUser;
      if (user != null) {
        await _ensureUserDocument(user.uid);
      }
    } catch (_) {
      // The game remains playable with local fallback when Firebase is offline.
    }
  }

  Future<void> _ensureUserDocument(String uid) async {
    final doc = FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(uid);
    final snapshot = await doc.get();
    final now = FieldValue.serverTimestamp();
    if (!snapshot.exists) {
      await doc.set({
        'uid': uid,
        'displayName': AppConstants.defaultDisplayName,
        'isGuest': true,
        'totalScore': 0,
        'completedPuzzle': 0,
        'bestTime': null,
        'createdAt': now,
        'updatedAt': now,
      });
      return;
    }

    await doc.set({'updatedAt': now}, SetOptions(merge: true));
  }
}
