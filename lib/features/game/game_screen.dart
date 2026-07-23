import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/utils/time_formatter.dart';
import '../../core/widgets/architecture_image_view.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/difficulty_badge.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../models/game_session_args.dart';
import '../../models/puzzle_piece_model.dart';
import '../../services/sound_service.dart';
import 'game_controller.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.args});

  final GameSessionArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final controller = GameController(
          puzzle: args.puzzle,
          difficulty: args.difficulty,
          soundService: context.read<SoundService>(),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) => controller.start());
        return controller;
      },
      child: _GameView(args: args),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView({required this.args});

  final GameSessionArgs args;

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  GameController? _controller;
  var _navigatedToResult = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<GameController>();
    if (_controller == controller) {
      return;
    }
    _controller?.removeListener(_handleStateChange);
    _controller = controller..addListener(_handleStateChange);
  }

  void _handleStateChange() {
    final controller = _controller;
    if (controller == null || _navigatedToResult) {
      return;
    }
    if (controller.phase == GamePhase.completed) {
      _navigatedToResult = true;
      final result = controller.buildResult();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.goNamed('result', extra: result);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleStateChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, controller, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) =>
              _confirmExit(context, controller),
          child: Scaffold(
            body: BlueprintBackground(
              showGlow: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      GameTopBar(
                        title: controller.puzzle.title,
                        subtitle: 'Build from an empty board',
                        onBack: () => _confirmExit(context, controller),
                        actions: [
                          DifficultyBadge(difficulty: controller.difficulty),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _GameHud(controller: controller),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final boardSize = math.min(
                              constraints.maxWidth - 28,
                              constraints.maxHeight * 0.58,
                            );
                            final safeBoardSize = boardSize
                                .clamp(260.0, 520.0)
                                .toDouble();
                            return Column(
                              children: [
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: safeBoardSize,
                                  height: safeBoardSize,
                                  child: _PuzzleBoard(
                                    controller: controller,
                                    boardSize: safeBoardSize,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: _GameControls(
                                    controller: controller,
                                    onPreview: () => _showPreview(context),
                                    onRestart: () =>
                                        _confirmRestart(context, controller),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: _PieceTray(
                                    controller: controller,
                                    pieceSize: math
                                        .min(
                                          92,
                                          safeBoardSize /
                                              controller.gridSize *
                                              1.15,
                                        )
                                        .toDouble(),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  if (controller.phase == GamePhase.preview ||
                      controller.phase == GamePhase.countdown)
                    _OpeningOverlay(controller: controller),
                  if (controller.phase == GamePhase.paused)
                    _PauseOverlay(
                      controller: controller,
                      onPreview: () => _showPreview(context),
                      onRestart: () => _confirmRestart(context, controller),
                    ),
                  if (controller.phase == GamePhase.gameOver)
                    _GameOverOverlay(controller: controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPreview(BuildContext context) {
    final controller = context.read<GameController>();
    if (!controller.consumePreviewUse()) {
      return;
    }
    context.read<SoundService>().play(GameSfx.click);
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassPanel(
            padding: const EdgeInsets.all(16),
            borderColor: AppTheme.gold.withValues(alpha: 0.45),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Preview Image',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                AspectRatio(
                  aspectRatio: 1,
                  child: ArchitectureImageView(puzzle: widget.args.puzzle),
                ),
                const SizedBox(height: 14),
                GameButton(
                  label: 'Close',
                  compact: true,
                  secondary: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRestart(
    BuildContext context,
    GameController controller,
  ) async {
    final restart = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmDialog(
        title: 'Restart Mission?',
        message: 'Timer, moves, and puzzle progress will reset.',
        confirmLabel: 'Restart',
      ),
    );
    if (restart == true) {
      _navigatedToResult = false;
      controller.restart();
    }
  }

  Future<void> _confirmExit(
    BuildContext context,
    GameController controller,
  ) async {
    if (controller.phase == GamePhase.completed) {
      return;
    }
    final exit = await showDialog<bool>(
      context: context,
      builder: (context) => _ConfirmDialog(
        title: 'Leave Mission?',
        message: 'Current puzzle progress will not be saved.',
        confirmLabel: 'Leave',
        danger: true,
      ),
    );
    if (exit == true && context.mounted) {
      context.goNamed('home');
    }
  }
}

class _GameHud extends StatelessWidget {
  const _GameHud({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final timerText = controller.remainingSeconds == null
        ? TimeFormatter.mmss(controller.elapsedSeconds)
        : TimeFormatter.mmss(controller.remainingSeconds!);
    return GlassPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _HudMetric(
                  icon: Icons.timer_rounded,
                  label: 'Timer',
                  value: timerText,
                  color:
                      controller.remainingSeconds != null &&
                          controller.remainingSeconds! <= 30
                      ? AppTheme.danger
                      : AppTheme.cyan,
                ),
              ),
              Expanded(
                child: _HudMetric(
                  icon: Icons.open_with_rounded,
                  label: 'Moves',
                  value: '${controller.moves}',
                  color: AppTheme.gold,
                ),
              ),
              Expanded(
                child: _HudMetric(
                  icon: Icons.bolt_rounded,
                  label: 'Score',
                  value: '${controller.liveScore}',
                  color: AppTheme.success,
                ),
              ),
              IconButton.filledTonal(
                onPressed: controller.phase == GamePhase.playing
                    ? controller.pause
                    : null,
                icon: const Icon(Icons.pause_rounded),
                tooltip: 'Pause',
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: controller.progress,
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation(AppTheme.gold),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Pieces Completed: ${controller.correctPlacements}/${controller.pieceCount}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _HudMetric extends StatelessWidget {
  const _HudMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Colors.white60),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PuzzleBoard extends StatelessWidget {
  const _PuzzleBoard({required this.controller, required this.boardSize});

  final GameController controller;
  final double boardSize;

  @override
  Widget build(BuildContext context) {
    const frameWidth = 16.0;
    const innerPadding = 4.0;
    final playableSize = boardSize - (frameWidth * 2) - (innerPadding * 2);
    final slotSize = (playableSize / controller.gridSize)
        .clamp(40.0, double.infinity)
        .toDouble();
    return Container(
      padding: const EdgeInsets.all(frameWidth),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFA85A2A), Color(0xFF6D321B), Color(0xFF2B160E)],
        ),
        border: Border.all(color: const Color(0xFFE4A05F), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: AppTheme.gold.withValues(alpha: 0.16),
            blurRadius: 20,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _WoodFramePainter())),
          Container(
            padding: const EdgeInsets.all(innerPadding),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: AppTheme.deepNavy.withValues(alpha: 0.94),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.78),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.42),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: AppTheme.cyan.withValues(alpha: 0.12),
                  blurRadius: 18,
                ),
              ],
            ),
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.pieceCount,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: controller.gridSize,
              ),
              itemBuilder: (context, index) {
                final row = index ~/ controller.gridSize;
                final col = index % controller.gridSize;
                return _BoardSlot(
                  controller: controller,
                  row: row,
                  col: col,
                  slotSize: slotSize,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WoodFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final screwPaint = Paint()
      ..color = const Color(0xFF35170C)
      ..style = PaintingStyle.fill;
    final screwHighlight = Paint()
      ..color = const Color(0xFFE0A069).withValues(alpha: 0.55)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    for (var i = 0; i < 8; i++) {
      final y = size.height * (0.12 + i * 0.11);
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y + 12), linePaint);
    }

    final screws = [
      const Offset(9, 9),
      Offset(size.width - 9, 9),
      Offset(9, size.height - 9),
      Offset(size.width - 9, size.height - 9),
    ];
    for (final screw in screws) {
      canvas.drawCircle(screw, 3.1, screwPaint);
      canvas.drawCircle(screw.translate(-0.8, -0.8), 1.1, screwHighlight);
    }
  }

  @override
  bool shouldRepaint(covariant _WoodFramePainter oldDelegate) => false;
}

class _BoardSlot extends StatelessWidget {
  const _BoardSlot({
    required this.controller,
    required this.row,
    required this.col,
    required this.slotSize,
  });

  final GameController controller;
  final int row;
  final int col;
  final double slotSize;

  @override
  Widget build(BuildContext context) {
    final piece = controller.pieceAt(row, col);
    final highlighted =
        controller.highlightedSlot?.row == row &&
        controller.highlightedSlot?.col == col;
    final edges = JigsawEdges.forPosition(
      row: row,
      col: col,
      gridSize: controller.gridSize,
    );
    return DragTarget<PuzzlePieceModel>(
      onWillAcceptWithDetails: (_) => controller.phase == GamePhase.playing,
      onAcceptWithDetails: (details) {
        controller.placePiece(details.data, row, col);
      },
      builder: (context, candidateData, rejectedData) {
        final hovering = candidateData.isNotEmpty;
        final fillColor = hovering
            ? AppTheme.gold.withValues(alpha: 0.2)
            : highlighted
            ? AppTheme.success.withValues(alpha: 0.24)
            : Colors.white.withValues(alpha: 0.035);
        final strokeColor = highlighted
            ? AppTheme.success
            : hovering
            ? AppTheme.gold
            : AppTheme.cyan.withValues(alpha: 0.28);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: EdgeInsets.zero,
          child: CustomPaint(
            painter: JigsawSlotPainter(
              edges: edges,
              fillColor: fillColor,
              strokeColor: strokeColor,
            ),
            child: piece == null
                ? Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white.withValues(alpha: 0.13),
                      size: slotSize * 0.22,
                    ),
                  )
                : _PlacedPiece(
                    piece: piece,
                    controller: controller,
                    size: slotSize,
                  ),
          ),
        );
      },
    );
  }
}

class _PlacedPiece extends StatelessWidget {
  const _PlacedPiece({
    required this.piece,
    required this.controller,
    required this.size,
  });

  final PuzzlePieceModel piece;
  final GameController controller;
  final double size;

  @override
  Widget build(BuildContext context) {
    final correctGlow = controller.lastCorrectPieceId == piece.id;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        boxShadow: correctGlow
            ? [
                BoxShadow(
                  color: AppTheme.success.withValues(alpha: 0.6),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: ArchitecturePieceView(
        puzzle: controller.puzzle,
        gridSize: controller.gridSize,
        row: piece.correctRow,
        col: piece.correctCol,
        size: size,
        borderColor: correctGlow
            ? AppTheme.success
            : Colors.black.withValues(alpha: 0.72),
      ),
    );
  }
}

class _PieceTray extends StatelessWidget {
  const _PieceTray({required this.controller, required this.pieceSize});

  final GameController controller;
  final double pieceSize;

  @override
  Widget build(BuildContext context) {
    final pieces = controller.trayPieces;
    return GlassPanel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Piece Tray', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Expanded(
            child: pieces.isEmpty
                ? const Center(child: Text('All pieces placed.'))
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final piece = pieces[index];
                      return Draggable<PuzzlePieceModel>(
                        data: piece,
                        onDragStarted: () {
                          controller.soundService.play(GameSfx.drag);
                          controller.soundService.lightImpact();
                        },
                        feedback: Material(
                          type: MaterialType.transparency,
                          child: _TrayPiece(
                            controller: controller,
                            piece: piece,
                            size: pieceSize,
                            dragging: true,
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.28,
                          child: _TrayPiece(
                            controller: controller,
                            piece: piece,
                            size: pieceSize,
                          ),
                        ),
                        child: _TrayPiece(
                          controller: controller,
                          piece: piece,
                          size: pieceSize,
                        ),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemCount: pieces.length,
                  ),
          ),
        ],
      ),
    );
  }
}

class _TrayPiece extends StatelessWidget {
  const _TrayPiece({
    required this.controller,
    required this.piece,
    required this.size,
    this.dragging = false,
  });

  final GameController controller;
  final PuzzlePieceModel piece;
  final double size;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    final wrong = controller.lastWrongPieceId == piece.id;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: wrong ? 1 : 0),
      duration: const Duration(milliseconds: 260),
      builder: (context, value, child) {
        final shake = math.sin(value * math.pi * 4) * 7;
        return Transform.translate(offset: Offset(shake, 0), child: child);
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox.square(
          dimension: size,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: ArchitecturePieceView(
              puzzle: controller.puzzle,
              gridSize: controller.gridSize,
              row: piece.correctRow,
              col: piece.correctCol,
              size: size - 4,
              borderColor: wrong ? AppTheme.danger : AppTheme.gold,
              shadowColor: dragging
                  ? AppTheme.gold.withValues(alpha: 0.55)
                  : Colors.black.withValues(alpha: 0.34),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameControls extends StatelessWidget {
  const _GameControls({
    required this.controller,
    required this.onPreview,
    required this.onRestart,
  });

  final GameController controller;
  final VoidCallback onPreview;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GameButton(
            label: 'Hint ${controller.hintsRemaining}',
            icon: Icons.lightbulb_rounded,
            compact: true,
            secondary: true,
            onPressed: controller.hintsRemaining > 0
                ? controller.useHint
                : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GameButton(
            label: controller.previewButtonLabel,
            icon: Icons.visibility_rounded,
            compact: true,
            secondary: true,
            onPressed: controller.canOpenPreview ? onPreview : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: GameButton(
            label: 'Shuffle',
            icon: Icons.shuffle_rounded,
            compact: true,
            secondary: true,
            onPressed: controller.shuffleTray,
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          onPressed: onRestart,
          icon: const Icon(Icons.restart_alt_rounded),
          tooltip: 'Restart',
        ),
      ],
    );
  }
}

class _OpeningOverlay extends StatelessWidget {
  const _OpeningOverlay({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final preview = controller.phase == GamePhase.preview;
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelWidth = math.min(constraints.maxWidth - 32, 720.0);
            final panelHeight = math.min(
              constraints.maxHeight - 32,
              panelWidth + 110,
            );
            return Center(
              child: SizedBox(
                width: panelWidth,
                height: preview ? panelHeight : null,
                child: GlassPanel(
                  padding: const EdgeInsets.all(18),
                  borderColor: AppTheme.gold.withValues(alpha: 0.5),
                  child: preview
                      ? Column(
                          children: [
                            Text(
                              'Memorize the Design',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Center(
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: ArchitectureImageView(
                                    puzzle: controller.puzzle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Starting in ${controller.previewRemaining}',
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${controller.countdownRemaining}',
                              style: const TextStyle(
                                fontSize: 86,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.gold,
                              ),
                            ),
                            Text(
                              'Board empty. Build it from zero.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.controller,
    required this.onPreview,
    required this.onRestart,
  });

  final GameController controller;
  final VoidCallback onPreview;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: GlassPanel(
            margin: const EdgeInsets.all(24),
            borderColor: AppTheme.cyan.withValues(alpha: 0.45),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.pause_circle_rounded,
                  size: 54,
                  color: AppTheme.gold,
                ),
                const SizedBox(height: 10),
                Text(
                  'Mission Paused',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 18),
                GameButton(
                  label: 'Resume',
                  icon: Icons.play_arrow_rounded,
                  onPressed: controller.resume,
                ),
                const SizedBox(height: 10),
                GameButton(
                  label: 'Restart',
                  icon: Icons.restart_alt_rounded,
                  secondary: true,
                  onPressed: onRestart,
                ),
                const SizedBox(height: 10),
                GameButton(
                  label: controller.previewButtonLabel,
                  icon: Icons.visibility_rounded,
                  secondary: true,
                  onPressed: controller.canOpenPreview ? onPreview : null,
                ),
                const SizedBox(height: 10),
                GameButton(
                  label: 'Back to Home',
                  icon: Icons.home_rounded,
                  danger: true,
                  onPressed: () => context.goNamed('home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: GlassPanel(
            margin: const EdgeInsets.all(24),
            borderColor: AppTheme.danger.withValues(alpha: 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.timer_off_rounded,
                  size: 58,
                  color: AppTheme.danger,
                ),
                const SizedBox(height: 10),
                Text(
                  'Time Is Up',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'The mission deadline has expired.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                GameButton(
                  label: 'Retry',
                  icon: Icons.replay_rounded,
                  onPressed: controller.restart,
                ),
                const SizedBox(height: 10),
                GameButton(
                  label: 'Back to Home',
                  icon: Icons.home_rounded,
                  secondary: true,
                  onPressed: () => context.goNamed('home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.danger = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassPanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GameButton(
                  label: 'Cancel',
                  compact: true,
                  secondary: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: 10),
                GameButton(
                  label: confirmLabel,
                  compact: true,
                  danger: danger,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
