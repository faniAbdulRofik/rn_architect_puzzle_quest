import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/game_difficulty.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../models/score_model.dart';
import '../../services/score_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'Leaderboard',
              subtitle: 'Top architect missions',
              onBack: () => context.goNamed('home'),
            ),
            Expanded(
              child: ResponsiveContent(
                maxWidth: 900,
                child: FutureBuilder<List<ScoreModel>>(
                  future: context.read<ScoreService>().fetchLeaderboard(),
                  builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final scores = snapshot.data ?? const <ScoreModel>[];
                  if (scores.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada score. Selesaikan puzzle pertama.',
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemBuilder: (context, index) =>
                        _LeaderboardCard(rank: index + 1, score: scores[index])
                            .animate()
                            .fadeIn(delay: (50 * index).ms)
                            .slideY(begin: 0.1),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemCount: scores.length,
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

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard({required this.rank, required this.score});

  final int rank;
  final ScoreModel score;

  @override
  Widget build(BuildContext context) {
    final topThree = rank <= 3;
    final difficulty = difficultyFromId(score.difficulty);
    return GlassPanel(
      borderColor: topThree
          ? AppTheme.gold.withValues(alpha: 0.48)
          : Colors.white.withValues(alpha: 0.12),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: topThree
                  ? AppTheme.gold.withValues(alpha: 0.18)
                  : AppTheme.cyan.withValues(alpha: 0.12),
              border: Border.all(
                color: topThree ? AppTheme.gold : AppTheme.cyan,
              ),
            ),
            child: Center(
              child: topThree
                  ? Icon(
                          Icons.emoji_events_rounded,
                          color: AppTheme.gold,
                          size: 28,
                        )
                        .animate(
                          onPlay: (controller) =>
                              controller.repeat(reverse: true),
                        )
                        .scaleXY(begin: 0.96, end: 1.08, duration: 900.ms)
                  : Text(
                      '#$rank',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  score.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  '${score.puzzleTitle} • ${difficulty.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    _RankInfo(
                      icon: Icons.timer_rounded,
                      text: TimeFormatter.mmss(score.timeInSeconds),
                    ),
                    _RankInfo(
                      icon: Icons.open_with_rounded,
                      text: '${score.moves} moves',
                    ),
                    _RankInfo(
                      icon: Icons.calendar_month_rounded,
                      text: _date(score.completedAt),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${score.score}',
            style: const TextStyle(
              color: AppTheme.gold,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
  }
}

class _RankInfo extends StatelessWidget {
  const _RankInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.cyan),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ],
    );
  }
}
