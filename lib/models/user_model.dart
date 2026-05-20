import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.displayName,
    required this.isGuest,
    required this.totalScore,
    required this.completedPuzzle,
    this.bestTime,
  });

  final String uid;
  final String displayName;
  final bool isGuest;
  final int totalScore;
  final int completedPuzzle;
  final int? bestTime;

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'Guest Architect',
      isGuest: data['isGuest'] as bool? ?? true,
      totalScore: (data['totalScore'] as num?)?.toInt() ?? 0,
      completedPuzzle: (data['completedPuzzle'] as num?)?.toInt() ?? 0,
      bestTime: (data['bestTime'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'displayName': displayName,
      'isGuest': isGuest,
      'totalScore': totalScore,
      'completedPuzzle': completedPuzzle,
      'bestTime': bestTime,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
