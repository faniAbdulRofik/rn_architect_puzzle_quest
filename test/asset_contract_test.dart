import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rn_architect_puzzle_quest/core/constants/fallback_puzzles.dart';

void main() {
  test('fallback puzzle asset keys match image files', () {
    for (final puzzle in FallbackPuzzles.all) {
      final assetFile = File('assets/images/${puzzle.assetKey}.png');

      expect(
        assetFile.existsSync(),
        isTrue,
        reason:
            'Missing local image for ${puzzle.id}. Expected ${assetFile.path}',
      );
    }
  });
}
