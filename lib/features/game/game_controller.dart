import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/constants/game_difficulty.dart';
import '../../core/utils/score_calculator.dart';
import '../../models/game_result_model.dart';
import '../../models/puzzle_model.dart';
import '../../models/puzzle_piece_model.dart';
import '../../services/sound_service.dart';

enum GamePhase { preview, countdown, playing, paused, completed, gameOver }

class SlotPosition {
  const SlotPosition(this.row, this.col);

  final int row;
  final int col;
}

class GameController extends ChangeNotifier {
  GameController({
    required this.puzzle,
    required this.difficulty,
    required this.soundService,
  });

  final PuzzleModel puzzle;
  final PuzzleDifficulty difficulty;
  final SoundService soundService;

  final _random = math.Random();
  Timer? _timer;
  var _disposed = false;

  late List<PuzzlePieceModel> _pieces;
  late List<String?> _board;

  GamePhase phase = GamePhase.preview;
  int previewRemaining = 3;
  int countdownRemaining = 3;
  int elapsedSeconds = 0;
  int moves = 0;
  int hintsRemaining = 0;
  int? previewUsesRemaining;
  int usedHints = 0;
  int correctPlacements = 0;
  int wrongAttempts = 0;
  String? lastCorrectPieceId;
  String? lastWrongPieceId;
  SlotPosition? highlightedSlot;

  List<PuzzlePieceModel> get pieces => List.unmodifiable(_pieces);
  List<PuzzlePieceModel> get trayPieces =>
      _pieces.where((piece) => !piece.isLocked).toList(growable: false);
  int get gridSize => difficulty.gridSize;
  int get pieceCount => difficulty.pieceCount;
  double get progress => correctPlacements / pieceCount;
  bool get hasTimeLimit => difficulty.timeLimit != null;
  bool get canOpenPreview =>
      phase == GamePhase.playing || phase == GamePhase.paused
      ? previewUsesRemaining == null || previewUsesRemaining! > 0
      : false;
  String get previewButtonLabel {
    if (previewUsesRemaining == null) {
      return 'Preview';
    }
    if (previewUsesRemaining == 0) {
      return 'Preview 0';
    }
    return 'Preview $previewUsesRemaining';
  }

  int? get remainingSeconds {
    final limit = difficulty.timeLimit;
    if (limit == null) {
      return null;
    }
    return math.max(0, limit.inSeconds - elapsedSeconds);
  }

  int get liveScore {
    return ScoreCalculator.calculate(
      difficulty: difficulty,
      timeInSeconds: elapsedSeconds,
      moves: moves,
      usedHints: usedHints,
    ).score;
  }

  bool get isInteractionLocked =>
      phase != GamePhase.playing || phase == GamePhase.paused;

  void start() {
    _resetBoard();
    _timer?.cancel();
    phase = GamePhase.preview;
    previewRemaining = 3;
    countdownRemaining = 3;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _safeNotify();
  }

  void restart() {
    start();
  }

  PuzzlePieceModel? pieceAt(int row, int col) {
    final id = _board[_slotIndex(row, col)];
    if (id == null) {
      return null;
    }
    return _pieces.firstWhere((piece) => piece.id == id);
  }

  bool placePiece(PuzzlePieceModel piece, int row, int col) {
    if (isInteractionLocked || piece.isLocked) {
      return false;
    }

    moves += 1;
    if (piece.correctRow == row && piece.correctCol == col) {
      _lockPiece(piece, row, col);
      soundService.play(GameSfx.dropCorrect);
      soundService.successImpact();
      lastCorrectPieceId = piece.id;
      _clearFeedbackLater(correct: true);
      _checkCompletion();
      _safeNotify();
      return true;
    }

    wrongAttempts += 1;
    lastWrongPieceId = piece.id;
    soundService.play(GameSfx.dropWrong);
    soundService.lightImpact();
    _clearFeedbackLater(correct: false);
    _safeNotify();
    return false;
  }

  void useHint() {
    if (hintsRemaining <= 0 || phase != GamePhase.playing) {
      return;
    }

    final piece = _pieces.firstWhere(
      (piece) => !piece.isLocked,
      orElse: () => _pieces.first,
    );
    if (piece.isLocked) {
      return;
    }

    hintsRemaining -= 1;
    usedHints += 1;
    highlightedSlot = SlotPosition(piece.correctRow, piece.correctCol);
    soundService.play(GameSfx.countdown);
    soundService.lightImpact();
    _safeNotify();

    Timer(const Duration(milliseconds: 650), () {
      if (_disposed || pieceAt(piece.correctRow, piece.correctCol) != null) {
        highlightedSlot = null;
        _safeNotify();
        return;
      }
      if (phase == GamePhase.playing) {
        _lockPiece(piece, piece.correctRow, piece.correctCol);
        highlightedSlot = null;
        lastCorrectPieceId = piece.id;
        _clearFeedbackLater(correct: true);
        _checkCompletion();
        _safeNotify();
      }
    });
  }

  bool consumePreviewUse() {
    if (!canOpenPreview) {
      return false;
    }
    if (previewUsesRemaining != null) {
      previewUsesRemaining = math.max(0, previewUsesRemaining! - 1);
      _safeNotify();
    }
    return true;
  }

  void shuffleTray() {
    if (phase != GamePhase.playing) {
      return;
    }
    _pieces.shuffle(_random);
    soundService.play(GameSfx.drag);
    _safeNotify();
  }

  void pause() {
    if (phase != GamePhase.playing) {
      return;
    }
    phase = GamePhase.paused;
    _safeNotify();
  }

  void resume() {
    if (phase != GamePhase.paused) {
      return;
    }
    phase = GamePhase.playing;
    _safeNotify();
  }

  GameResultModel buildResult() {
    final breakdown = ScoreCalculator.calculate(
      difficulty: difficulty,
      timeInSeconds: elapsedSeconds,
      moves: moves,
      usedHints: usedHints,
    );
    final accuracyBase = math.max(moves, correctPlacements);
    final accuracy = accuracyBase == 0
        ? 100.0
        : (correctPlacements / accuracyBase * 100).clamp(0, 100).toDouble();

    return GameResultModel(
      puzzle: puzzle,
      difficulty: difficulty,
      timeInSeconds: elapsedSeconds,
      moves: moves,
      score: breakdown.score,
      stars: breakdown.stars,
      usedHints: usedHints,
      accuracy: accuracy,
      badge: breakdown.badge,
    );
  }

  void _resetBoard() {
    elapsedSeconds = 0;
    moves = 0;
    hintsRemaining = difficulty.hintCount;
    previewUsesRemaining = difficulty.previewLimit;
    usedHints = 0;
    correctPlacements = 0;
    wrongAttempts = 0;
    lastCorrectPieceId = null;
    lastWrongPieceId = null;
    highlightedSlot = null;
    _board = List<String?>.filled(pieceCount, null);
    _pieces = [
      for (var row = 0; row < gridSize; row++)
        for (var col = 0; col < gridSize; col++)
          PuzzlePieceModel(id: '${row}_$col', correctRow: row, correctCol: col),
    ]..shuffle(_random);
  }

  void _tick() {
    if (_disposed || phase == GamePhase.paused) {
      return;
    }

    switch (phase) {
      case GamePhase.preview:
        previewRemaining -= 1;
        if (previewRemaining <= 0) {
          phase = GamePhase.countdown;
          soundService.play(GameSfx.countdown);
        }
        break;
      case GamePhase.countdown:
        countdownRemaining -= 1;
        soundService.play(GameSfx.countdown);
        if (countdownRemaining <= 0) {
          phase = GamePhase.playing;
        }
        break;
      case GamePhase.playing:
        elapsedSeconds += 1;
        final remaining = remainingSeconds;
        if (remaining != null && remaining <= 0) {
          phase = GamePhase.gameOver;
          _timer?.cancel();
          soundService.play(GameSfx.dropWrong);
        }
        break;
      case GamePhase.completed:
      case GamePhase.gameOver:
      case GamePhase.paused:
        break;
    }
    _safeNotify();
  }

  void _lockPiece(PuzzlePieceModel piece, int row, int col) {
    final boardIndex = _slotIndex(row, col);
    if (_board[boardIndex] != null) {
      return;
    }
    final pieceIndex = _pieces.indexWhere(
      (candidate) => candidate.id == piece.id,
    );
    if (pieceIndex == -1 || _pieces[pieceIndex].isLocked) {
      return;
    }

    _board[boardIndex] = piece.id;
    _pieces[pieceIndex] = _pieces[pieceIndex].copyWith(
      currentRow: row,
      currentCol: col,
      isPlaced: true,
      isLocked: true,
    );
    correctPlacements += 1;
  }

  void _checkCompletion() {
    if (correctPlacements < pieceCount) {
      return;
    }
    phase = GamePhase.completed;
    _timer?.cancel();
    soundService.play(GameSfx.victory);
  }

  void _clearFeedbackLater({required bool correct}) {
    Timer(const Duration(milliseconds: 650), () {
      if (_disposed) {
        return;
      }
      if (correct) {
        lastCorrectPieceId = null;
      } else {
        lastWrongPieceId = null;
      }
      _safeNotify();
    });
  }

  int _slotIndex(int row, int col) => row * gridSize + col;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
