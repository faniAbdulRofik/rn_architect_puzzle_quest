import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/game_difficulty.dart';
import '../models/game_result_model.dart';
import '../models/score_model.dart';
import 'auth_service.dart';
import 'local_storage_service.dart';

class HomeStats {
  const HomeStats({
    required this.totalScore,
    required this.completedPuzzle,
    required this.bestTime,
    required this.currentRank,
  });

  final int totalScore;
  final int completedPuzzle;
  final int? bestTime;
  final String currentRank;
}

class ScoreService {
  ScoreService({
    required this.firebaseEnabled,
    required this.authService,
    required this.localStorageService,
  });

  final bool firebaseEnabled;
  final AuthService authService;
  final LocalStorageService localStorageService;

  Future<void> submitResult(GameResultModel result) async {
    final score = ScoreModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      uid: authService.currentUid,
      displayName: authService.displayName,
      puzzleId: result.puzzle.id,
      puzzleTitle: result.puzzle.title,
      difficulty: result.difficulty.id,
      score: result.score,
      timeInSeconds: result.timeInSeconds,
      moves: result.moves,
      stars: result.stars,
      usedHints: result.usedHints,
      completedAt: DateTime.now(),
    );

    await localStorageService.addLocalScore(score);
    await localStorageService.setWinStreak(localStorageService.winStreak + 1);

    if (!firebaseEnabled) {
      return;
    }

    final firestore = FirebaseFirestore.instance;
    try {
      await firestore
          .collection(AppConstants.scoresCollection)
          .add(score.toFirestore());
    } catch (_) {
      // Local score was already saved, so gameplay completion is never lost.
    }

    try {
      await _updateUserProgress(score);
    } catch (_) {
      // Progress is helpful for collection state, but should not block stats.
    }

    try {
      await _updateUserStats(score);
    } catch (_) {
      // Local score was already saved, so gameplay completion is never lost.
    }
  }

  Future<List<ScoreModel>> fetchLeaderboard() async {
    if (firebaseEnabled) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection(AppConstants.scoresCollection)
            .orderBy('score', descending: true)
            .limit(50)
            .get();
        final scores = snapshot.docs.map(ScoreModel.fromFirestore).toList();
        if (scores.isNotEmpty) {
          return scores;
        }
      } catch (_) {
        // Fallback below.
      }
    }

    final localScores = localStorageService.getLocalScores();
    localScores.sort((a, b) => b.score.compareTo(a.score));
    return localScores.take(50).toList();
  }

  Future<HomeStats> fetchHomeStats() async {
    final localScores = localStorageService.getLocalScores();
    var totalScore = localScores.fold<int>(
      0,
      (total, score) => total + score.score,
    );
    var completed = localScores.length;
    int? bestTime = localScores.isEmpty
        ? null
        : localScores
              .map((score) => score.timeInSeconds)
              .reduce((a, b) => a < b ? a : b);

    if (firebaseEnabled) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(authService.currentUid)
            .get();
        final data = snapshot.data();
        if (data != null) {
          totalScore = (data['totalScore'] as num?)?.toInt() ?? totalScore;
          completed = (data['completedPuzzle'] as num?)?.toInt() ?? completed;
          bestTime = (data['bestTime'] as num?)?.toInt() ?? bestTime;
        }
      } catch (_) {
        // Keep local stats.
      }
    }

    return HomeStats(
      totalScore: totalScore,
      completedPuzzle: completed,
      bestTime: bestTime,
      currentRank: _rankName(totalScore),
    );
  }

  Future<void> _updateUserProgress(ScoreModel score) async {
    final progressId = '${score.uid}_${score.puzzleId}_${score.difficulty}';
    final ref = FirebaseFirestore.instance
        .collection(AppConstants.progressCollection)
        .doc(progressId);
    final snapshot = await ref.get();
    final data = snapshot.data();
    final bestScore = (data?['bestScore'] as num?)?.toInt() ?? 0;
    final bestTime = (data?['bestTime'] as num?)?.toInt();
    final bestMoves = (data?['bestMoves'] as num?)?.toInt();
    final completedCount = (data?['completedCount'] as num?)?.toInt() ?? 0;

    await ref.set({
      'uid': score.uid,
      'puzzleId': score.puzzleId,
      'difficulty': score.difficulty,
      'bestScore': score.score > bestScore ? score.score : bestScore,
      'bestTime': bestTime == null || score.timeInSeconds < bestTime
          ? score.timeInSeconds
          : bestTime,
      'bestMoves': bestMoves == null || score.moves < bestMoves
          ? score.moves
          : bestMoves,
      'stars': score.stars,
      'completedCount': completedCount + 1,
      'lastCompletedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _updateUserStats(ScoreModel score) async {
    final ref = FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(score.uid);
    final snapshot = await ref.get();
    final data = snapshot.data();
    final bestTime = (data?['bestTime'] as num?)?.toInt();

    await ref.set({
      'uid': score.uid,
      'displayName': score.displayName,
      'isGuest': true,
      'totalScore': FieldValue.increment(score.score),
      'completedPuzzle': FieldValue.increment(1),
      'bestTime': bestTime == null || score.timeInSeconds < bestTime
          ? score.timeInSeconds
          : bestTime,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String _rankName(int totalScore) {
    if (totalScore >= PuzzleDifficulty.expert.baseScore * 4) {
      return 'Grand Architect';
    }
    if (totalScore >= PuzzleDifficulty.hard.baseScore * 6) {
      return 'Master Architect';
    }
    if (totalScore >= PuzzleDifficulty.medium.baseScore * 4) {
      return 'Senior Builder';
    }
    if (totalScore >= PuzzleDifficulty.easy.baseScore * 3) {
      return 'Project Designer';
    }
    return 'Apprentice';
  }
}
