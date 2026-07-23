import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/game_difficulty.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/architecture_image_view.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../core/widgets/star_rating.dart';
import '../../models/puzzle_model.dart';
import '../../models/score_model.dart';
import '../../services/puzzle_service.dart';
import '../../services/score_service.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'Collection',
              subtitle: 'Architecture gallery progress',
              onBack: () => context.goNamed('home'),
            ),
            Expanded(
              child: ResponsiveContent(
                maxWidth: 1200,
                child: FutureBuilder<List<PuzzleModel>>(
                  future: context.read<PuzzleService>().fetchPuzzles(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final puzzles = snapshot.data ?? const <PuzzleModel>[];
                    return FutureBuilder<List<ScoreModel>>(
                      future: context
                          .read<ScoreService>()
                          .fetchCurrentUserScores(),
                      builder: (context, scoreSnapshot) {
                        if (scoreSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final scores =
                            scoreSnapshot.data ?? const <ScoreModel>[];
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 1050
                                ? 4
                                : constraints.maxWidth >= 720
                                ? 3
                                : 2;
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                24,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.72,
                                  ),
                              itemCount: puzzles.length,
                              itemBuilder: (context, index) {
                                return _CollectionCard(
                                  puzzle: puzzles[index],
                                  scores: scores,
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.puzzle, required this.scores});

  final PuzzleModel puzzle;
  final List<ScoreModel> scores;

  @override
  Widget build(BuildContext context) {
    final puzzleScores = scores.where((score) => score.puzzleId == puzzle.id);
    final best = puzzleScores.isEmpty
        ? null
        : puzzleScores.reduce((a, b) => a.score >= b.score ? a : b);
    final completed = best != null;
    return GlassPanel(
      padding: const EdgeInsets.all(10),
      borderColor: completed
          ? AppTheme.gold.withValues(alpha: 0.38)
          : Colors.white12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: ArchitectureImageView(puzzle: puzzle)),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: completed
                          ? AppTheme.success.withValues(alpha: 0.9)
                          : AppTheme.blueprint.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      completed ? 'Completed' : 'Unlocked',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            puzzle.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            puzzle.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          StarRating(stars: best?.stars ?? 0, size: 16),
          const SizedBox(height: 6),
          Text(
            'Best ${best?.score ?? 0} • ${TimeFormatter.compact(best?.timeInSeconds)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            children: puzzle.difficultyAvailable
                .map((id) => difficultyFromId(id))
                .map(
                  (difficulty) =>
                      Icon(difficulty.icon, color: difficulty.color, size: 16),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
