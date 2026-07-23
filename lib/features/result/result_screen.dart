import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/game_difficulty.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/architecture_image_view.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../core/widgets/star_rating.dart';
import '../../models/game_result_model.dart';
import '../../models/game_session_args.dart';
import '../../services/score_service.dart';
import '../../services/sound_service.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result});

  final GameResultModel result;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final ConfettiController _confettiController;
  var _submitted = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    )..play();
    WidgetsBinding.instance.addPostFrameCallback((_) => _submitScore());
  }

  Future<void> _submitScore() async {
    if (_submitted) {
      return;
    }
    _submitted = true;
    final soundService = context.read<SoundService>();
    final scoreService = context.read<ScoreService>();
    await soundService.play(GameSfx.success);
    await scoreService.submitResult(widget.result);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    return Scaffold(
      body: BlueprintBackground(
        child: Stack(
          children: [
            SafeArea(
              child: ResponsiveContent(
                maxWidth: 720,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                  children: [
                  Text(
                    'Mission Completed!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Center(child: StarRating(stars: result.stars, size: 34)),
                  const SizedBox(height: 18),
                  AspectRatio(
                    aspectRatio: 1,
                    child: ArchitectureImageView(puzzle: result.puzzle),
                  ),
                  const SizedBox(height: 16),
                  GlassPanel(
                    borderColor: AppTheme.gold.withValues(alpha: 0.42),
                    child: Column(
                      children: [
                        Text(
                          '${result.score}',
                          style: const TextStyle(
                            fontSize: 46,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.gold,
                          ),
                        ),
                        Text(
                          result.badge,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        _ResultGrid(result: result),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GameButton(
                    label: 'Play Again',
                    icon: Icons.replay_rounded,
                    onPressed: () => context.goNamed(
                      'game',
                      extra: GameSessionArgs(
                        puzzle: result.puzzle,
                        difficulty: result.difficulty,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'Next Puzzle',
                    icon: Icons.navigate_next_rounded,
                    secondary: true,
                    onPressed: () => context.goNamed(
                      'puzzleSelection',
                      pathParameters: {'difficulty': result.difficulty.id},
                    ),
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'Leaderboard',
                    icon: Icons.emoji_events_rounded,
                    secondary: true,
                    onPressed: () => context.goNamed('leaderboard'),
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'Home',
                    icon: Icons.home_rounded,
                    secondary: true,
                    onPressed: () => context.goNamed('home'),
                  ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.05,
                numberOfParticles: 22,
                gravity: 0.18,
                colors: const [
                  AppTheme.gold,
                  AppTheme.cyan,
                  AppTheme.success,
                  Colors.white,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultGrid extends StatelessWidget {
  const _ResultGrid({required this.result});

  final GameResultModel result;

  @override
  Widget build(BuildContext context) {
    final items = [
      _ResultItem('Difficulty', result.difficulty.label, Icons.speed_rounded),
      _ResultItem(
        'Time',
        TimeFormatter.mmss(result.timeInSeconds),
        Icons.timer_rounded,
      ),
      _ResultItem('Moves', '${result.moves}', Icons.open_with_rounded),
      _ResultItem(
        'Accuracy',
        '${result.accuracy.toStringAsFixed(0)}%',
        Icons.gps_fixed_rounded,
      ),
      _ResultItem('Hints Used', '${result.usedHints}', Icons.lightbulb_rounded),
      _ResultItem('Stars', '${result.stars}/3', Icons.star_rounded),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.35,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _ResultMetric(item: items[index]),
    );
  }
}

class _ResultItem {
  const _ResultItem(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({required this.item});

  final _ResultItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(item.icon, color: AppTheme.cyan, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Colors.white60),
                ),
                Text(
                  item.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
