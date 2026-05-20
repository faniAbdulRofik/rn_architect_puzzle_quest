import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/local_storage_service.dart';
import 'services/puzzle_service.dart';
import 'services/score_service.dart';
import 'services/sound_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseEnabled = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseEnabled = true;
  } catch (_) {
    firebaseEnabled = false;
  }

  final localStorageService = LocalStorageService();
  await localStorageService.init();

  final authService = AuthService(firebaseEnabled: firebaseEnabled);
  await authService.ensureSignedIn();

  runApp(
    RNArchitectPuzzleQuestApp(
      firebaseEnabled: firebaseEnabled,
      localStorageService: localStorageService,
      authService: authService,
      puzzleService: PuzzleService(firebaseEnabled: firebaseEnabled),
      scoreService: ScoreService(
        firebaseEnabled: firebaseEnabled,
        authService: authService,
        localStorageService: localStorageService,
      ),
      storageService: StorageService(firebaseEnabled: firebaseEnabled),
      soundService: SoundService(localStorageService),
    ),
  );
}
