import 'package:cloud_firestore/cloud_firestore.dart';

class PuzzleModel {
  const PuzzleModel({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.difficultyAvailable,
    required this.isActive,
    required this.order,
    required this.assetKey,
  });

  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String thumbnailUrl;
  final List<String> difficultyAvailable;
  final bool isActive;
  final int order;
  final String assetKey;

  bool get hasNetworkImage => imageUrl.startsWith('http');

  factory PuzzleModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? {};
    return PuzzleModel.fromMap(snapshot.id, data);
  }

  factory PuzzleModel.fromMap(String id, Map<String, dynamic> data) {
    return PuzzleModel(
      id: id,
      title: data['title'] as String? ?? 'Untitled Project',
      category: data['category'] as String? ?? 'Architecture',
      imageUrl: data['imageUrl'] as String? ?? '',
      thumbnailUrl: data['thumbnailUrl'] as String? ?? '',
      difficultyAvailable:
          (data['difficultyAvailable'] as List<dynamic>? ??
                  const ['easy', 'medium', 'hard', 'expert'])
              .map((value) => value.toString())
              .toList(),
      isActive: data['isActive'] as bool? ?? true,
      order: (data['order'] as num?)?.toInt() ?? 0,
      assetKey: data['assetKey'] as String? ?? id,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category,
      'imageUrl': imageUrl,
      'thumbnailUrl': thumbnailUrl,
      'difficultyAvailable': difficultyAvailable,
      'isActive': isActive,
      'order': order,
      'assetKey': assetKey,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
