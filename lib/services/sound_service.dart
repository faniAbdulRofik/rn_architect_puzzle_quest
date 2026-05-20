import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'local_storage_service.dart';

enum GameSfx {
  click('sounds/click.mp3'),
  drag('sounds/drag.mp3'),
  dropCorrect('sounds/drop_correct.mp3'),
  dropWrong('sounds/drop_wrong.mp3'),
  success('sounds/success.mp3'),
  countdown('sounds/countdown.mp3'),
  victory('sounds/victory.mp3');

  const GameSfx(this.assetPath);
  final String assetPath;
}

class SoundService {
  SoundService(this.localStorageService, {bool enablePlayback = true})
    : _player = enablePlayback ? AudioPlayer() : null;

  final LocalStorageService localStorageService;
  final AudioPlayer? _player;

  Future<void> play(GameSfx sfx) async {
    if (!localStorageService.soundEnabled) {
      return;
    }
    final player = _player;
    if (player == null) {
      return;
    }
    try {
      await player.stop();
      await player.play(AssetSource(sfx.assetPath));
    } catch (_) {
      // Audio files are intentionally placeholder-ready.
    }
  }

  Future<void> lightImpact() async {
    if (!localStorageService.vibrationEnabled) {
      return;
    }
    await HapticFeedback.lightImpact();
  }

  Future<void> successImpact() async {
    if (!localStorageService.vibrationEnabled) {
      return;
    }
    await HapticFeedback.mediumImpact();
  }

  Future<void> dispose() async {
    await _player?.dispose();
  }
}
