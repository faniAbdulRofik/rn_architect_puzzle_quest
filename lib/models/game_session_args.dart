import '../core/constants/game_difficulty.dart';
import 'puzzle_model.dart';

class GameSessionArgs {
  const GameSessionArgs({required this.puzzle, required this.difficulty});

  final PuzzleModel puzzle;
  final PuzzleDifficulty difficulty;
}
