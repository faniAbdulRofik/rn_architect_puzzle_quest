import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/settings/settings_controller.dart';
import '../services/auth_service.dart';
import '../services/local_storage_service.dart';
import '../services/puzzle_service.dart';
import '../services/score_service.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import 'router.dart';
import 'theme.dart';

class RNArchitectPuzzleQuestApp extends StatelessWidget {
  const RNArchitectPuzzleQuestApp({
    super.key,
    required this.firebaseEnabled,
    required this.localStorageService,
    required this.authService,
    required this.puzzleService,
    required this.scoreService,
    required this.storageService,
    required this.soundService,
  });

  final bool firebaseEnabled;
  final LocalStorageService localStorageService;
  final AuthService authService;
  final PuzzleService puzzleService;
  final ScoreService scoreService;
  final StorageService storageService;
  final SoundService soundService;

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.createRouter();

    return MultiProvider(
      providers: [
        Provider<bool>.value(value: firebaseEnabled),
        Provider<LocalStorageService>.value(value: localStorageService),
        Provider<AuthService>.value(value: authService),
        Provider<PuzzleService>.value(value: puzzleService),
        Provider<ScoreService>.value(value: scoreService),
        Provider<StorageService>.value(value: storageService),
        Provider<SoundService>.value(value: soundService),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsController(localStorageService, soundService, scoreService)
                ..load(),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'RN Architect Puzzle Quest',
        theme: AppTheme.darkTheme,
        routerConfig: router,
      ),
    );
  }
}
