import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  FirebaseService({required this.enabled});

  final bool enabled;

  FirebaseFirestore? get firestore =>
      enabled ? FirebaseFirestore.instance : null;

  FirebaseStorage? get storage => enabled ? FirebaseStorage.instance : null;

  static bool get isInitialized => Firebase.apps.isNotEmpty;
}
