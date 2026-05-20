import 'package:flutter_test/flutter_test.dart';
import 'package:rn_architect_puzzle_quest/core/constants/game_difficulty.dart';
import 'package:rn_architect_puzzle_quest/core/utils/score_calculator.dart';

void main() {
  test('score is never negative and awards completion stars', () {
    final result = ScoreCalculator.calculate(
      difficulty: PuzzleDifficulty.easy,
      timeInSeconds: 9999,
      moves: 999,
      usedHints: 3,
    );

    expect(result.score, 0);
    expect(result.stars, 1);
  });

  test('perfect fast run earns three stars', () {
    final result = ScoreCalculator.calculate(
      difficulty: PuzzleDifficulty.hard,
      timeInSeconds: 80,
      moves: PuzzleDifficulty.hard.pieceCount,
      usedHints: 0,
    );

    expect(result.stars, 3);
    expect(result.badge, 'Master Architect');
  });

  test('expert difficulty has higher scoring and badge support', () {
    final result = ScoreCalculator.calculate(
      difficulty: PuzzleDifficulty.expert,
      timeInSeconds: 180,
      moves: PuzzleDifficulty.expert.pieceCount,
      usedHints: 1,
    );

    expect(PuzzleDifficulty.expert.gridSize, 6);
    expect(result.score, greaterThan(PuzzleDifficulty.hard.baseScore));
    expect(result.badge, 'Grand Architect');
  });
}
