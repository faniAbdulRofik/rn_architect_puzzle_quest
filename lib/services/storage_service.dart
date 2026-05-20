import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({required this.firebaseEnabled});

  final bool firebaseEnabled;

  Future<String?> getDownloadUrl(String storagePath) async {
    if (!firebaseEnabled || storagePath.isEmpty) {
      return null;
    }

    try {
      return FirebaseStorage.instance.ref(storagePath).getDownloadURL();
    } catch (_) {
      return null;
    }
  }
}
