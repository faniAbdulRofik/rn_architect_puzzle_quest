import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/fallback_puzzles.dart';
import '../core/constants/game_difficulty.dart';
import '../models/puzzle_model.dart';

class PuzzleService {
  PuzzleService({required this.firebaseEnabled});

  final bool firebaseEnabled;

  Future<List<PuzzleModel>> fetchPuzzles({PuzzleDifficulty? difficulty}) async {
    if (firebaseEnabled) {
      try {
        final query = await FirebaseFirestore.instance
            .collection(AppConstants.puzzlesCollection)
            .where('isActive', isEqualTo: true)
            .orderBy('order')
            .get();
        final remotePuzzles = query.docs
            .map(PuzzleModel.fromFirestore)
            .where(
              (puzzle) =>
                  difficulty == null ||
                  puzzle.difficultyAvailable.contains(difficulty.id),
            )
            .toList();
        if (remotePuzzles.isNotEmpty) {
          return remotePuzzles;
        }
      } catch (_) {
        // Fallback below keeps the gameplay available during Firebase setup.
      }
    }

    return FallbackPuzzles.all
        .where(
          (puzzle) =>
              difficulty == null ||
              puzzle.difficultyAvailable.contains(difficulty.id),
        )
        .toList();
  }

  Future<void> seedFallbackPuzzles() async {
    if (!firebaseEnabled) {
      return;
    }

    final batch = FirebaseFirestore.instance.batch();
    for (final puzzle in FallbackPuzzles.all) {
      final ref = FirebaseFirestore.instance
          .collection(AppConstants.puzzlesCollection)
          .doc(puzzle.id);
      batch.set(ref, puzzle.toFirestore(), SetOptions(merge: true));
    }
    await batch.commit();
  }
}
