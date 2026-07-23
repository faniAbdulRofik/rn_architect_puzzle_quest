import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'local_storage_service.dart';

enum GameSfx {
  click('sounds/click.ogg'),
  drag('sounds/drag.ogg'),
  dropCorrect('sounds/drop_correct.ogg'),
  dropWrong('sounds/drop_wrong.ogg'),
  success('sounds/success.ogg'),
  countdown('sounds/countdown.ogg'),
  victory('sounds/victory.ogg');

  const GameSfx(this.assetPath);
  final String assetPath;
}

class SoundService {
  SoundService(this.localStorageService, {bool enablePlayback = true})
    : _player = enablePlayback ? AudioPlayer() : null,
      _musicPlayer = enablePlayback ? AudioPlayer() : null;

  final LocalStorageService localStorageService;
  final AudioPlayer? _player;
  final AudioPlayer? _musicPlayer;

  static const _musicAsset = 'music/cozy_puzzle.ogg';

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

  Future<void> syncMusic() async {
    await setMusicEnabled(localStorageService.musicEnabled);
  }

  Future<void> setMusicEnabled(bool enabled) async {
    final player = _musicPlayer;
    if (player == null) {
      return;
    }
    try {
      if (!enabled) {
        await player.stop();
        return;
      }
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0.22);
      await player.play(AssetSource(_musicAsset));
    } catch (_) {
      // Keep the app usable if audio playback is unavailable on a device.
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
    await _musicPlayer?.dispose();
  }
}
