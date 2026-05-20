import 'package:flutter/material.dart';

enum PuzzleDifficulty { easy, medium, hard, expert }

extension PuzzleDifficultyX on PuzzleDifficulty {
  String get id => name;

  String get label {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 'Easy';
      case PuzzleDifficulty.medium:
        return 'Medium';
      case PuzzleDifficulty.hard:
        return 'Hard';
      case PuzzleDifficulty.expert:
        return 'Expert';
    }
  }

  int get gridSize {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 3;
      case PuzzleDifficulty.medium:
        return 4;
      case PuzzleDifficulty.hard:
        return 5;
      case PuzzleDifficulty.expert:
        return 6;
    }
  }

  int get pieceCount => gridSize * gridSize;

  int get baseScore {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 1000;
      case PuzzleDifficulty.medium:
        return 2500;
      case PuzzleDifficulty.hard:
        return 5000;
      case PuzzleDifficulty.expert:
        return 8000;
    }
  }

  int get timePenalty {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 1;
      case PuzzleDifficulty.medium:
        return 2;
      case PuzzleDifficulty.hard:
        return 3;
      case PuzzleDifficulty.expert:
        return 4;
    }
  }

  int get movePenalty {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 5;
      case PuzzleDifficulty.medium:
        return 8;
      case PuzzleDifficulty.hard:
        return 12;
      case PuzzleDifficulty.expert:
        return 15;
    }
  }

  int get hintCount {
    switch (this) {
      case PuzzleDifficulty.easy:
        return 3;
      case PuzzleDifficulty.medium:
        return 2;
      case PuzzleDifficulty.hard:
        return 1;
      case PuzzleDifficulty.expert:
        return 1;
    }
  }

  int? get previewLimit => null;

  Duration? get timeLimit => null;

  int get rewardScore => baseScore;

  Color get color {
    switch (this) {
      case PuzzleDifficulty.easy:
        return const Color(0xFF40E6B8);
      case PuzzleDifficulty.medium:
        return const Color(0xFFF7C04A);
      case PuzzleDifficulty.hard:
        return const Color(0xFFFF6B7A);
      case PuzzleDifficulty.expert:
        return const Color(0xFFB8F35D);
    }
  }

  IconData get icon {
    switch (this) {
      case PuzzleDifficulty.easy:
        return Icons.grid_3x3_rounded;
      case PuzzleDifficulty.medium:
        return Icons.grid_4x4_rounded;
      case PuzzleDifficulty.hard:
        return Icons.grid_on_rounded;
      case PuzzleDifficulty.expert:
        return Icons.dashboard_customize_rounded;
    }
  }
}

PuzzleDifficulty difficultyFromId(String value) {
  return PuzzleDifficulty.values.firstWhere(
    (difficulty) => difficulty.name == value.toLowerCase(),
    orElse: () => PuzzleDifficulty.easy,
  );
}
