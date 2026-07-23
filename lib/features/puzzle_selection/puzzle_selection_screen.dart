import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/game_difficulty.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/architecture_image_view.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/difficulty_badge.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../core/widgets/star_rating.dart';
import '../../models/game_session_args.dart';
import '../../models/puzzle_model.dart';
import '../../models/score_model.dart';
import '../../services/puzzle_service.dart';
import '../../services/score_service.dart';

class PuzzleSelectionScreen extends StatelessWidget {
  const PuzzleSelectionScreen({super.key, required this.difficulty});

  final PuzzleDifficulty difficulty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'Architecture Missions',
              subtitle: '${difficulty.label} - ${difficulty.pieceCount} pieces',
              onBack: () => context.goNamed('difficulty'),
              actions: [DifficultyBadge(difficulty: difficulty)],
            ),
            Expanded(
              child: ResponsiveContent(
                maxWidth: 900,
                child: FutureBuilder<List<PuzzleModel>>(
                  future: context.read<PuzzleService>().fetchPuzzles(
                    difficulty: difficulty,
                  ),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final puzzles = snapshot.data ?? const <PuzzleModel>[];
                    if (puzzles.isEmpty) {
                      return const Center(
                        child: Text('No active puzzle found.'),
                      );
                    }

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
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemBuilder: (context, index) {
                            final puzzle = puzzles[index];
                            return _PuzzleMissionCard(
                                  puzzle: puzzle,
                                  difficulty: difficulty,
                                  scores: scores,
                                  onTap: () => context.goNamed(
                                    'game',
                                    extra: GameSessionArgs(
                                      puzzle: puzzle,
                                      difficulty: difficulty,
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: (60 * index).ms)
                                .slideX(begin: 0.08);
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemCount: puzzles.length,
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

class _PuzzleMissionCard extends StatelessWidget {
  const _PuzzleMissionCard({
    required this.puzzle,
    required this.difficulty,
    required this.scores,
    required this.onTap,
  });

  final PuzzleModel puzzle;
  final PuzzleDifficulty difficulty;
  final List<ScoreModel> scores;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final best = _bestScore(scores);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: GlassPanel(
        padding: const EdgeInsets.all(12),
        borderColor: AppTheme.cyan.withValues(alpha: 0.24),
        child: Row(
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: ArchitectureImageView(puzzle: puzzle),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    puzzle.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    puzzle.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MiniStatus(
                        icon: best == null
                            ? Icons.radio_button_unchecked_rounded
                            : Icons.check_circle_rounded,
                        label: best == null ? 'Unlocked' : 'Completed',
                        color: best == null ? AppTheme.cyan : AppTheme.success,
                      ),
                      _MiniStatus(
                        icon: Icons.bolt_rounded,
                        label: 'Best ${best?.score ?? 0}',
                        color: AppTheme.gold,
                      ),
                      _MiniStatus(
                        icon: Icons.timer_rounded,
                        label: TimeFormatter.compact(best?.timeInSeconds),
                        color: AppTheme.cyan,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StarRating(stars: best?.stars ?? 0, size: 16),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill_rounded, color: AppTheme.gold),
          ],
        ),
      ),
    );
  }

  ScoreModel? _bestScore(List<ScoreModel> scores) {
    final filtered = scores.where(
      (score) =>
          score.puzzleId == puzzle.id && score.difficulty == difficulty.id,
    );
    if (filtered.isEmpty) {
      return null;
    }
    return filtered.reduce((a, b) => a.score >= b.score ? a : b);
  }
}

class _MiniStatus extends StatelessWidget {
  const _MiniStatus({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
