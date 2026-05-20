import 'package:flutter_test/flutter_test.dart';
import 'package:rn_architect_puzzle_quest/core/constants/fallback_puzzles.dart';
import 'package:rn_architect_puzzle_quest/core/constants/game_difficulty.dart';
import 'package:rn_architect_puzzle_quest/features/game/game_controller.dart';
import 'package:rn_architect_puzzle_quest/services/local_storage_service.dart';
import 'package:rn_architect_puzzle_quest/services/sound_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all difficulties start from an empty board with tray pieces', () {
    for (final difficulty in PuzzleDifficulty.values) {
      final controller = _newController(difficulty);
      controller.start();

      expect(controller.gridSize, difficulty.gridSize);
      expect(controller.pieceCount, difficulty.pieceCount);
      expect(controller.trayPieces.length, difficulty.pieceCount);
      for (var row = 0; row < difficulty.gridSize; row++) {
        for (var col = 0; col < difficulty.gridSize; col++) {
          expect(controller.pieceAt(row, col), isNull);
        }
      }

      controller.dispose();
    }
  });

  test('pieces only lock when dropped into the correct board slot', () {
    final controller = _newController(PuzzleDifficulty.easy)..start();
    controller.phase = GamePhase.playing;
    final piece = controller.trayPieces.first;
    final wrongRow = (piece.correctRow + 1) % controller.gridSize;

    expect(controller.placePiece(piece, wrongRow, piece.correctCol), isFalse);
    expect(controller.moves, 1);
    expect(
      controller.trayPieces.any((candidate) => candidate.id == piece.id),
      isTrue,
    );
    expect(controller.pieceAt(piece.correctRow, piece.correctCol), isNull);

    expect(
      controller.placePiece(piece, piece.correctRow, piece.correctCol),
      isTrue,
    );
    expect(controller.moves, 2);
    expect(
      controller.pieceAt(piece.correctRow, piece.correctCol)?.id,
      piece.id,
    );
    expect(
      controller.trayPieces.any((candidate) => candidate.id == piece.id),
      isFalse,
    );

    controller.dispose();
  });

  test('all difficulties have unlimited preview and no time limit', () {
    for (final difficulty in PuzzleDifficulty.values) {
      final controller = _newController(difficulty)..start();
      controller.phase = GamePhase.playing;

      expect(controller.hasTimeLimit, isFalse);
      expect(controller.remainingSeconds, isNull);
      expect(controller.previewUsesRemaining, isNull);
      expect(controller.canOpenPreview, isTrue);
      expect(controller.consumePreviewUse(), isTrue);
      expect(controller.canOpenPreview, isTrue);

      controller.dispose();
    }
  });

  test('expert difficulty uses a 6x6 board', () {
    final controller = _newController(PuzzleDifficulty.expert)..start();

    expect(controller.gridSize, 6);
    expect(controller.pieceCount, 36);
    expect(controller.trayPieces.length, 36);

    controller.dispose();
  });
}

GameController _newController(PuzzleDifficulty difficulty) {
  return GameController(
    puzzle: FallbackPuzzles.all.first,
    difficulty: difficulty,
    soundService: _SilentSoundService(),
  );
}

class _SilentSoundService extends SoundService {
  _SilentSoundService() : super(LocalStorageService(), enablePlayback: false);

  @override
  Future<void> play(GameSfx sfx) async {}

  @override
  Future<void> lightImpact() async {}

  @override
  Future<void> successImpact() async {}
}
