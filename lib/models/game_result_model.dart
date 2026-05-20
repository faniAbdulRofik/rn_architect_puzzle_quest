import '../core/constants/game_difficulty.dart';
import 'puzzle_model.dart';

class GameResultModel {
  const GameResultModel({
    required this.puzzle,
    required this.difficulty,
    required this.timeInSeconds,
    required this.moves,
    required this.score,
    required this.stars,
    required this.usedHints,
    required this.accuracy,
    required this.badge,
  });

  final PuzzleModel puzzle;
  final PuzzleDifficulty difficulty;
  final int timeInSeconds;
  final int moves;
  final int score;
  final int stars;
  final int usedHints;
  final double accuracy;
  final String badge;
}
