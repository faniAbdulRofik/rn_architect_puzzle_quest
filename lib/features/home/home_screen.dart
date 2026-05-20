import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/score_badge.dart';
import '../../services/score_service.dart';
import '../../services/sound_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: SafeArea(
          child: Column(
            children: [
              const GameTopBar(
                title: AppConstants.appName,
                subtitle: 'Welcome, Architect!',
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {},
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    children: [
                      _HeroLobbyCard(),
                      const SizedBox(height: 16),
                      FutureBuilder<HomeStats>(
                        future: context.read<ScoreService>().fetchHomeStats(),
                        builder: (context, snapshot) {
                          final stats =
                              snapshot.data ??
                              const HomeStats(
                                totalScore: 0,
                                completedPuzzle: 0,
                                bestTime: null,
                                currentRank: 'Apprentice',
                              );
                          return GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.8,
                            children: [
                              ScoreBadge(
                                label: 'Total Score',
                                value: '${stats.totalScore}',
                                icon: Icons.bolt_rounded,
                                color: AppTheme.gold,
                              ),
                              ScoreBadge(
                                label: 'Best Time',
                                value: TimeFormatter.compact(stats.bestTime),
                                icon: Icons.timer_rounded,
                              ),
                              ScoreBadge(
                                label: 'Completed',
                                value: '${stats.completedPuzzle}',
                                icon: Icons.task_alt_rounded,
                                color: AppTheme.success,
                              ),
                              ScoreBadge(
                                label: 'Current Rank',
                                value: stats.currentRank,
                                icon: Icons.workspace_premium_rounded,
                                color: AppTheme.gold,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),
                      _HomeMenuButton(
                        label: 'Play Game',
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => context.goNamed('difficulty'),
                      ),
                      _HomeMenuButton(
                        label: 'Leaderboard',
                        icon: Icons.emoji_events_rounded,
                        secondary: true,
                        onPressed: () => context.goNamed('leaderboard'),
                      ),
                      _HomeMenuButton(
                        label: 'Collection',
                        icon: Icons.collections_bookmark_rounded,
                        secondary: true,
                        onPressed: () => context.goNamed('collection'),
                      ),
                      _HomeMenuButton(
                        label: 'Settings',
                        icon: Icons.settings_rounded,
                        secondary: true,
                        onPressed: () => context.goNamed('settings'),
                      ),
                      _HomeMenuButton(
                        label: 'About RN_ARCHITECT',
                        icon: Icons.business_rounded,
                        secondary: true,
                        onPressed: () => context.goNamed('about'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroLobbyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      borderColor: AppTheme.gold.withValues(alpha: 0.34),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child:
                Icon(
                      Icons.architecture_rounded,
                      size: 82,
                      color: AppTheme.gold.withValues(alpha: 0.18),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .moveY(begin: -4, end: 8, duration: 1800.ms),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mission Lobby',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Bangun komposisi desain arsitektur dari potongan acak dan kumpulkan badge terbaik.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _LobbyChip(icon: Icons.grid_on_rounded, label: 'Blueprint'),
                  _LobbyChip(icon: Icons.star_rounded, label: 'Stars'),
                  _LobbyChip(icon: Icons.timer_rounded, label: 'Timer'),
                ],
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.08);
  }
}

class _LobbyChip extends StatelessWidget {
  const _LobbyChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: AppTheme.deepNavy),
      label: Text(label),
      backgroundColor: AppTheme.gold,
      labelStyle: const TextStyle(
        color: AppTheme.deepNavy,
        fontWeight: FontWeight.w900,
      ),
      side: BorderSide.none,
    );
  }
}

class _HomeMenuButton extends StatelessWidget {
  const _HomeMenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.secondary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GameButton(
        label: label,
        icon: icon,
        secondary: secondary,
        onPressed: () {
          context.read<SoundService>().play(GameSfx.click);
          onPressed();
        },
      ),
    );
  }
}
