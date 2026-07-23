import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';

class AuthService {
  AuthService({required this.firebaseEnabled});

  final bool firebaseEnabled;
  var _googleInitialized = false;

  firebase_auth.User? get firebaseUser =>
      firebaseEnabled ? firebase_auth.FirebaseAuth.instance.currentUser : null;

  String get currentUid => firebaseUser?.uid ?? 'local_guest';
  String get displayName =>
      firebaseUser?.displayName ?? AppConstants.defaultDisplayName;
  bool get isSignedIn => firebaseUser != null && !firebaseUser!.isAnonymous;

  Future<bool> signInWithGoogle() async {
    if (!firebaseEnabled) {
      throw StateError('Firebase is not available.');
    }
    final auth = firebase_auth.FirebaseAuth.instance;
    firebase_auth.UserCredential credential;

    if (kIsWeb) {
      final provider = firebase_auth.GoogleAuthProvider()
        ..setCustomParameters({'prompt': 'select_account'});
      credential = await auth.signInWithPopup(provider);
    } else {
      final googleSignIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await googleSignIn.initialize();
        _googleInitialized = true;
      }
      final googleUser = await googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final googleCredential = firebase_auth.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      credential = await auth.signInWithCredential(googleCredential);
    }

    final user = credential.user;
    if (user == null) {
      throw StateError('Google account could not be loaded.');
    }
    final needsName = await _ensureUserDocument(user.uid);
    return needsName;
  }

  Future<void> updatePlayerName(String name) async {
    final user = firebaseUser;
    final cleanName = name.trim();
    if (user == null || cleanName.length < 2) {
      throw ArgumentError('Player name must contain at least 2 characters.');
    }
    await user.updateDisplayName(cleanName);
    await user.reload();
    await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set({
          'displayName': cleanName,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<void> signOut() async {
    await firebase_auth.FirebaseAuth.instance.signOut();
    if (!kIsWeb && _googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
  }

  Future<bool> _ensureUserDocument(String uid) async {
    final doc = FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(uid);
    final snapshot = await doc.get();
    final now = FieldValue.serverTimestamp();
    if (!snapshot.exists) {
      await doc.set({
        'uid': uid,
        'displayName': '',
        'isGuest': false,
        'totalScore': 0,
        'completedPuzzle': 0,
        'bestTime': null,
        'createdAt': now,
        'updatedAt': now,
      });
      return true;
    }

    await doc.set({'updatedAt': now}, SetOptions(merge: true));
    final savedName = snapshot.data()?['displayName'] as String?;
    if (savedName != null && savedName.trim().isNotEmpty) {
      if (firebaseUser?.displayName != savedName) {
        await firebaseUser?.updateDisplayName(savedName);
        await firebaseUser?.reload();
      }
      return false;
    }
    return true;
  }
}
