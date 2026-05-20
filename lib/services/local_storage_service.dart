import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/score_model.dart';

class LocalStorageService {
  SharedPreferences? _preferences;

  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  SharedPreferences get _prefs {
    final preferences = _preferences;
    if (preferences == null) {
      throw StateError('LocalStorageService has not been initialized.');
    }
    return preferences;
  }

  bool get onboardingComplete =>
      _prefs.getBool(AppConstants.onboardingCompleteKey) ?? false;

  Future<void> setOnboardingComplete(bool value) {
    return _prefs.setBool(AppConstants.onboardingCompleteKey, value);
  }

  bool get soundEnabled => _prefs.getBool(AppConstants.soundEnabledKey) ?? true;
  bool get musicEnabled => _prefs.getBool(AppConstants.musicEnabledKey) ?? true;
  bool get vibrationEnabled =>
      _prefs.getBool(AppConstants.vibrationEnabledKey) ?? true;

  Future<void> setSoundEnabled(bool value) {
    return _prefs.setBool(AppConstants.soundEnabledKey, value);
  }

  Future<void> setMusicEnabled(bool value) {
    return _prefs.setBool(AppConstants.musicEnabledKey, value);
  }

  Future<void> setVibrationEnabled(bool value) {
    return _prefs.setBool(AppConstants.vibrationEnabledKey, value);
  }

  int get winStreak => _prefs.getInt(AppConstants.winStreakKey) ?? 0;

  Future<void> setWinStreak(int value) {
    return _prefs.setInt(AppConstants.winStreakKey, value);
  }

  List<ScoreModel> getLocalScores() {
    final encoded = _prefs.getString(AppConstants.localScoresKey);
    if (encoded == null || encoded.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! List<dynamic>) {
        return [];
      }
      return decoded.whereType<Map<dynamic, dynamic>>().map((data) {
        final scoreData = data.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        return ScoreModel.fromMap(scoreData['id'] as String? ?? '', scoreData);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addLocalScore(ScoreModel score) async {
    final scores = getLocalScores();
    final data = [
      score.toMap()..['id'] = score.id,
      ...scores.take(99).map((score) => score.toMap()..['id'] = score.id),
    ];
    await _prefs.setString(AppConstants.localScoresKey, jsonEncode(data));
  }

  Future<void> resetLocalProgress() async {
    await _prefs.remove(AppConstants.localScoresKey);
    await _prefs.setInt(AppConstants.winStreakKey, 0);
  }
}
