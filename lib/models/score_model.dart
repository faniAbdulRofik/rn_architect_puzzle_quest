import 'package:cloud_firestore/cloud_firestore.dart';

class ScoreModel {
  const ScoreModel({
    required this.id,
    required this.uid,
    required this.displayName,
    required this.puzzleId,
    required this.puzzleTitle,
    required this.difficulty,
    required this.score,
    required this.timeInSeconds,
    required this.moves,
    required this.stars,
    required this.usedHints,
    required this.completedAt,
  });

  final String id;
  final String uid;
  final String displayName;
  final String puzzleId;
  final String puzzleTitle;
  final String difficulty;
  final int score;
  final int timeInSeconds;
  final int moves;
  final int stars;
  final int usedHints;
  final DateTime completedAt;

  factory ScoreModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return ScoreModel.fromMap(snapshot.id, snapshot.data() ?? {});
  }

  factory ScoreModel.fromMap(String id, Map<String, dynamic> data) {
    final completedAt = data['completedAt'];
    return ScoreModel(
      id: id,
      uid: data['uid'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'Guest Architect',
      puzzleId: data['puzzleId'] as String? ?? '',
      puzzleTitle: data['puzzleTitle'] as String? ?? 'Architecture Puzzle',
      difficulty: data['difficulty'] as String? ?? 'easy',
      score: (data['score'] as num?)?.toInt() ?? 0,
      timeInSeconds: (data['timeInSeconds'] as num?)?.toInt() ?? 0,
      moves: (data['moves'] as num?)?.toInt() ?? 0,
      stars: (data['stars'] as num?)?.toInt() ?? 1,
      usedHints: (data['usedHints'] as num?)?.toInt() ?? 0,
      completedAt: completedAt is Timestamp
          ? completedAt.toDate()
          : DateTime.tryParse(completedAt.toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'puzzleId': puzzleId,
      'puzzleTitle': puzzleTitle,
      'difficulty': difficulty,
      'score': score,
      'timeInSeconds': timeInSeconds,
      'moves': moves,
      'stars': stars,
      'usedHints': usedHints,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {...toMap(), 'completedAt': FieldValue.serverTimestamp()};
  }
}
