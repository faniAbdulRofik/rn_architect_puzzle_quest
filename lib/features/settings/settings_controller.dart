import 'package:flutter/foundation.dart';

import '../../services/local_storage_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._localStorageService);

  final LocalStorageService _localStorageService;

  bool soundEnabled = true;
  bool musicEnabled = true;
  bool vibrationEnabled = true;

  void load() {
    soundEnabled = _localStorageService.soundEnabled;
    musicEnabled = _localStorageService.musicEnabled;
    vibrationEnabled = _localStorageService.vibrationEnabled;
    notifyListeners();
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
  }

  Future<void> setVibrationEnabled(bool value) async {
    vibrationEnabled = value;
    notifyListeners();
    await _localStorageService.setVibrationEnabled(value);
  }

  Future<void> resetLocalProgress() async {
    await _localStorageService.resetLocalProgress();
    notifyListeners();
  }
}
