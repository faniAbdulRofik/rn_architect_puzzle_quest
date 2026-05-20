import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../constants/game_difficulty.dart';
import 'glass_panel.dart';
import 'star_rating.dart';

class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.trailing,
    this.reward,
    this.stars,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? reward;
  final int? stars;

  factory MissionCard.difficulty({
    Key? key,
    required PuzzleDifficulty difficulty,
    required VoidCallback onTap,
  }) {
    return MissionCard(
      key: key,
      title: '${difficulty.label} Mission',
      subtitle:
          '${difficulty.gridSize}x${difficulty.gridSize} grid - ${difficulty.pieceCount} pieces - ${difficulty.hintCount} hints - no timer',
      icon: difficulty.icon,
      color: difficulty.color,
      reward: '+${difficulty.rewardScore} score',
      stars: difficulty == PuzzleDifficulty.easy
          ? 1
          : difficulty == PuzzleDifficulty.medium
          ? 2
          : 3,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: GlassPanel(
        padding: const EdgeInsets.all(16),
        borderColor: color.withValues(alpha: 0.34),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.8),
                    color.withValues(alpha: 0.18),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.24),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Icon(icon, size: 30, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (reward != null || stars != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (reward != null)
                          Text(
                            reward!,
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        if (stars != null) StarRating(stars: stars!, size: 17),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded, color: color, size: 30),
          ],
        ),
      ),
    );
  }
}
