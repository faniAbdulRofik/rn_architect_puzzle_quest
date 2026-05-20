import '../constants/game_difficulty.dart';

class ScoreBreakdown {
  const ScoreBreakdown({
    required this.score,
    required this.stars,
    required this.badge,
  });

  final int score;
  final int stars;
  final String badge;
}

class ScoreCalculator {
  const ScoreCalculator._();

  static ScoreBreakdown calculate({
    required PuzzleDifficulty difficulty,
    required int timeInSeconds,
    required int moves,
    required int usedHints,
  }) {
    var bonus = 0;
    if (usedHints == 0) {
      bonus += 300;
    }
    if (_isFastFinish(difficulty, timeInSeconds)) {
      bonus += 500;
    }
    if (moves <= difficulty.pieceCount + difficulty.gridSize) {
      bonus += 300;
    }

    final rawScore =
        difficulty.baseScore -
        (timeInSeconds * difficulty.timePenalty) -
        (moves * difficulty.movePenalty) +
        bonus;
    final score = rawScore < 0 ? 0 : rawScore;
    final maxPossible = difficulty.baseScore + 1100;
    final ratio = maxPossible == 0 ? 0 : score / maxPossible;

    final stars = ratio >= 0.8
        ? 3
        : ratio >= 0.5
        ? 2
        : 1;

    return ScoreBreakdown(
      score: score,
      stars: stars,
      badge: _badgeFor(stars, difficulty, usedHints),
    );
  }

  static bool _isFastFinish(PuzzleDifficulty difficulty, int seconds) {
    switch (difficulty) {
      case PuzzleDifficulty.easy:
        return seconds <= 120;
      case PuzzleDifficulty.medium:
        return seconds <= 180;
      case PuzzleDifficulty.hard:
        return seconds <= 120;
      case PuzzleDifficulty.expert:
        return seconds <= 240;
    }
  }

  static String _badgeFor(
    int stars,
    PuzzleDifficulty difficulty,
    int usedHints,
  ) {
    if (stars == 3 && usedHints == 0) {
      return 'Master Architect';
    }
    if (difficulty == PuzzleDifficulty.expert && stars >= 2) {
      return 'Grand Architect';
    }
    if (difficulty == PuzzleDifficulty.hard && stars >= 2) {
      return 'Blueprint Commander';
    }
    if (stars >= 2) {
      return 'Project Builder';
    }
    return 'Junior Designer';
  }
}
