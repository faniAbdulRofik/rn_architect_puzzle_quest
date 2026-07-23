import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_difficulty.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/mission_card.dart';
import '../../core/widgets/responsive_content.dart';

class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'Choose Your Challenge',
              subtitle: 'Select mission difficulty',
              onBack: () => context.goNamed('home'),
            ),
            Expanded(
              child: ResponsiveContent(
                maxWidth: 760,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  itemBuilder: (context, index) {
                    final difficulty = PuzzleDifficulty.values[index];
                    return MissionCard.difficulty(
                        difficulty: difficulty,
                        onTap: () => context.goNamed(
                          'puzzleSelection',
                          pathParameters: {'difficulty': difficulty.id},
                        ),
                      )
                      .animate()
                      .fadeIn(delay: (80 * index).ms)
                      .slideY(begin: 0.16);
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemCount: PuzzleDifficulty.values.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
