import 'package:flutter/foundation.dart';

import '../../services/local_storage_service.dart';
import '../../services/score_service.dart';
import '../../services/sound_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(
    this._localStorageService,
    this._soundService,
    this._scoreService,
  );

  final LocalStorageService _localStorageService;
  final SoundService _soundService;
  final ScoreService _scoreService;

  bool soundEnabled = true;
  bool musicEnabled = true;
  bool vibrationEnabled = true;

  void load() {
    soundEnabled = _localStorageService.soundEnabled;
    musicEnabled = _localStorageService.musicEnabled;
    vibrationEnabled = _localStorageService.vibrationEnabled;
    notifyListeners();
    _soundService.syncMusic();
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    notifyListeners();
    await _localStorageService.setSoundEnabled(value);
  }

  Future<void> setMusicEnabled(bool value) async {
    musicEnabled = value;
    notifyListeners();
    await _localStorageService.setMusicEnabled(value);
    await _soundService.setMusicEnabled(value);
  }

  Future<void> setVibrationEnabled(bool value) async {
    vibrationEnabled = value;
    notifyListeners();
    await _localStorageService.setVibrationEnabled(value);
  }

  Future<void> resetAllGameData() async {
    await _scoreService.resetAllGameData();
    soundEnabled = true;
    musicEnabled = true;
    vibrationEnabled = true;
    await _soundService.syncMusic();
    notifyListeners();
  }
}
