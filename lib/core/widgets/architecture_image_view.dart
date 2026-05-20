import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../models/puzzle_model.dart';

class ArchitectureImageView extends StatelessWidget {
  const ArchitectureImageView({
    super.key,
    required this.puzzle,
    this.borderRadius = 8,
  });

  final PuzzleModel puzzle;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: _ArchitectureImageContent(puzzle: puzzle),
    );
  }
}

class ArchitecturePieceView extends StatelessWidget {
  const ArchitecturePieceView({
    super.key,
    required this.puzzle,
    required this.gridSize,
    required this.row,
    required this.col,
    required this.size,
    this.borderColor,
    this.shadowColor,
  });

  final PuzzleModel puzzle;
  final int gridSize;
  final int row;
  final int col;
  final double size;
  final Color? borderColor;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final fullSize = size * gridSize;
    final edges = JigsawEdges.forPosition(
      row: row,
      col: col,
      gridSize: gridSize,
    );

    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: JigsawPieceShadowPainter(
                edges: edges,
                color: shadowColor ?? Colors.black.withValues(alpha: 0.38),
              ),
            ),
          ),
          ClipPath(
            clipper: JigsawPieceClipper(edges),
            child: ClipRect(
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: -col * size,
                    top: -row * size,
                    width: fullSize,
                    height: fullSize,
                    child: _ArchitectureImageContent(puzzle: puzzle),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: JigsawPieceBorderPainter(
                edges: edges,
                color: borderColor ?? Colors.black.withValues(alpha: 0.72),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class JigsawEdges {
  const JigsawEdges({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  final int top;
  final int right;
  final int bottom;
  final int left;

  factory JigsawEdges.forPosition({
    required int row,
    required int col,
    required int gridSize,
  }) {
    return JigsawEdges(
      top: row == 0 ? 0 : -_horizontalEdge(row - 1, col, gridSize),
      right: col == gridSize - 1 ? 0 : _verticalEdge(row, col, gridSize),
      bottom: row == gridSize - 1 ? 0 : _horizontalEdge(row, col, gridSize),
      left: col == 0 ? 0 : -_verticalEdge(row, col - 1, gridSize),
    );
  }

  static int _verticalEdge(int row, int col, int gridSize) {
    return ((row * 37 + col * 19 + gridSize * 11).isEven) ? 1 : -1;
  }

  static int _horizontalEdge(int row, int col, int gridSize) {
    return ((row * 23 + col * 41 + gridSize * 7).isEven) ? -1 : 1;
  }
}

class JigsawPieceClipper extends CustomClipper<Path> {
  const JigsawPieceClipper(this.edges);

  final JigsawEdges edges;

  @override
  Path getClip(Size size) => buildJigsawPath(size, edges);

  @override
  bool shouldReclip(covariant JigsawPieceClipper oldClipper) {
    return oldClipper.edges != edges;
  }
}

class JigsawSlotPainter extends CustomPainter {
  const JigsawSlotPainter({
    required this.edges,
    required this.fillColor,
    required this.strokeColor,
    this.strokeWidth = 1.2,
  });

  final JigsawEdges edges;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildJigsawPath(size, edges);
    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant JigsawSlotPainter oldDelegate) {
    return oldDelegate.edges != edges ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class JigsawPieceShadowPainter extends CustomPainter {
  const JigsawPieceShadowPainter({required this.edges, required this.color});

  final JigsawEdges edges;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawShadow(buildJigsawPath(size, edges), color, 3.5, false);
  }

  @override
  bool shouldRepaint(covariant JigsawPieceShadowPainter oldDelegate) {
    return oldDelegate.edges != edges || oldDelegate.color != color;
  }
}

class JigsawPieceBorderPainter extends CustomPainter {
  const JigsawPieceBorderPainter({required this.edges, required this.color});

  final JigsawEdges edges;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildJigsawPath(size, edges);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
  }

  @override
  bool shouldRepaint(covariant JigsawPieceBorderPainter oldDelegate) {
    return oldDelegate.edges != edges || oldDelegate.color != color;
  }
}

Path buildJigsawPath(Size size, JigsawEdges edges) {
  // Keep only a tiny inset so neighboring jigsaw outlines sit nearly flush.
  final margin = math.max(0.8, size.shortestSide * 0.018);
  final left = margin;
  final top = margin;
  final right = size.width - margin;
  final bottom = size.height - margin;

  return Path()
    ..moveTo(left, top)
    .._jigsawEdge(
      Offset(left, top),
      Offset(right, top),
      const Offset(0, -1),
      edges.top,
    )
    .._jigsawEdge(
      Offset(right, top),
      Offset(right, bottom),
      const Offset(1, 0),
      edges.right,
    )
    .._jigsawEdge(
      Offset(right, bottom),
      Offset(left, bottom),
      const Offset(0, 1),
      edges.bottom,
    )
    .._jigsawEdge(
      Offset(left, bottom),
      Offset(left, top),
      const Offset(-1, 0),
      edges.left,
    )
    ..close();
}

extension _JigsawPathX on Path {
  void _jigsawEdge(Offset start, Offset end, Offset normal, int sign) {
    if (sign == 0) {
      lineTo(end.dx, end.dy);
      return;
    }

    final direction = end - start;
    final length = direction.distance;
    if (length <= 0) {
      return;
    }

    final unit = direction / length;
    final depth = length * 0.105 * sign;
    final neckStart = start + unit * (length * 0.34);
    final neckEnd = start + unit * (length * 0.66);
    final center = start + unit * (length * 0.5);
    final peak = center + normal * depth;

    lineTo(neckStart.dx, neckStart.dy);
    cubicTo(
      neckStart.dx + unit.dx * length * 0.05,
      neckStart.dy + unit.dy * length * 0.05,
      center.dx - unit.dx * length * 0.14 + normal.dx * depth,
      center.dy - unit.dy * length * 0.14 + normal.dy * depth,
      peak.dx,
      peak.dy,
    );
    cubicTo(
      center.dx + unit.dx * length * 0.14 + normal.dx * depth,
      center.dy + unit.dy * length * 0.14 + normal.dy * depth,
      neckEnd.dx - unit.dx * length * 0.05,
      neckEnd.dy - unit.dy * length * 0.05,
      neckEnd.dx,
      neckEnd.dy,
    );
    lineTo(end.dx, end.dy);
  }
}

class _ArchitectureImageContent extends StatelessWidget {
  const _ArchitectureImageContent({required this.puzzle});

  final PuzzleModel puzzle;

  @override
  Widget build(BuildContext context) {
    final url = puzzle.imageUrl.isNotEmpty
        ? puzzle.imageUrl
        : puzzle.thumbnailUrl;
    final assetKey = puzzle.assetKey.isNotEmpty ? puzzle.assetKey : puzzle.id;
    final candidates = [
      'assets/images/$assetKey.jpg',
      'assets/images/$assetKey.jpeg',
      'assets/images/$assetKey.png',
      'assets/images/$assetKey.webp',
    ];

    return _AssetCandidateImage(
      puzzle: puzzle,
      candidates: candidates,
      index: 0,
      fallback: _NetworkOrPlaceholder(puzzle: puzzle, url: url),
    );
  }
}

class _NetworkOrPlaceholder extends StatelessWidget {
  const _NetworkOrPlaceholder({required this.puzzle, required this.url});

  final PuzzleModel puzzle;
  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, _) => _PlaceholderCanvas(puzzle: puzzle),
        errorWidget: (context, url, error) =>
            _PlaceholderCanvas(puzzle: puzzle),
      );
    }
    return _PlaceholderCanvas(puzzle: puzzle);
  }
}

class _AssetCandidateImage extends StatelessWidget {
  const _AssetCandidateImage({
    required this.puzzle,
    required this.candidates,
    required this.index,
    required this.fallback,
  });

  final PuzzleModel puzzle;
  final List<String> candidates;
  final int index;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    if (index >= candidates.length) {
      return fallback;
    }

    return Image.asset(
      candidates[index],
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return _AssetCandidateImage(
          puzzle: puzzle,
          candidates: candidates,
          index: index + 1,
          fallback: fallback,
        );
      },
    );
  }
}

class _PlaceholderCanvas extends StatelessWidget {
  const _PlaceholderCanvas({required this.puzzle});

  final PuzzleModel puzzle;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ArchitectureIllustrationPainter(puzzle.assetKey),
      child: const SizedBox.expand(),
    );
  }
}

class _ArchitectureIllustrationPainter extends CustomPainter {
  const _ArchitectureIllustrationPainter(this.assetKey);

  final String assetKey;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final palette = _palette(assetKey);
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: palette.background,
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    _drawGrid(canvas, size);
    _drawBlueprintTexture(canvas, size, palette);
    switch (assetKey) {
      case 'interior_design':
        _drawInterior(canvas, size, palette);
        break;
      case 'blueprint_plan':
        _drawPlan(canvas, size, palette);
        break;
      case 'building_facade':
        _drawFacade(canvas, size, palette);
        break;
      case 'minimalist_home':
        _drawMinimalHome(canvas, size, palette);
        break;
      case 'rn_architect_project':
        _drawProject(canvas, size, palette);
        break;
      default:
        _drawModernHouse(canvas, size, palette);
        break;
    }

    final labelPaint = TextPainter(
      text: TextSpan(
        text: 'RN_ARCHITECT',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.46),
          fontWeight: FontWeight.w900,
          fontSize: size.shortestSide * 0.055,
          letterSpacing: 0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width * 0.8);
    labelPaint.paint(canvas, Offset(size.width * 0.08, size.height * 0.08));
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = math.max(0.8, size.shortestSide * 0.002);
    for (var x = 0.0; x < size.width; x += size.width / 10) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += size.height / 10) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawBlueprintTexture(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final fineLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = math.max(1.0, size.shortestSide * 0.003)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final accentLine = Paint()
      ..color = palette.accent.withValues(alpha: 0.24)
      ..strokeWidth = math.max(1.2, size.shortestSide * 0.004)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final glowFill = Paint()
      ..color = palette.accent.withValues(alpha: 0.09)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 6; i++) {
      final y = h * (0.16 + i * 0.13);
      canvas.drawLine(Offset(w * 0.07, y), Offset(w * 0.93, y), fineLine);
    }

    for (var i = 0; i < 5; i++) {
      final x = w * (0.12 + i * 0.18);
      canvas.drawLine(Offset(x, h * 0.12), Offset(x, h * 0.88), fineLine);
    }

    final modules = <Rect>[
      Rect.fromLTWH(w * 0.08, h * 0.2, w * 0.17, h * 0.16),
      Rect.fromLTWH(w * 0.32, h * 0.12, w * 0.21, h * 0.18),
      Rect.fromLTWH(w * 0.68, h * 0.18, w * 0.18, h * 0.2),
      Rect.fromLTWH(w * 0.13, h * 0.58, w * 0.24, h * 0.19),
      Rect.fromLTWH(w * 0.47, h * 0.64, w * 0.16, h * 0.18),
      Rect.fromLTWH(w * 0.72, h * 0.54, w * 0.17, h * 0.24),
    ];

    for (final module in modules) {
      canvas.drawRect(module, glowFill);
      canvas.drawRect(module, accentLine);
      canvas.drawLine(module.topLeft, module.bottomRight, fineLine);
    }

    for (var i = 0; i < 9; i++) {
      final x = w * (0.08 + (i % 3) * 0.36);
      final y = h * (0.18 + (i ~/ 3) * 0.29);
      canvas.drawCircle(
        Offset(x, y),
        w * 0.014,
        Paint()..color = palette.accent.withValues(alpha: 0.44),
      );
    }
  }

  void _drawModernHouse(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(palette.accent, size);
    final fill = Paint()..color = palette.primary.withValues(alpha: 0.68);
    final roof = Path()
      ..moveTo(w * 0.16, h * 0.48)
      ..lineTo(w * 0.5, h * 0.22)
      ..lineTo(w * 0.86, h * 0.48)
      ..lineTo(w * 0.78, h * 0.53)
      ..lineTo(w * 0.5, h * 0.34)
      ..lineTo(w * 0.22, h * 0.53)
      ..close();
    canvas.drawPath(
      roof,
      Paint()..color = palette.accent.withValues(alpha: 0.82),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.48, w * 0.56, h * 0.34),
      fill,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.32, h * 0.56, w * 0.12, h * 0.12),
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.56, h * 0.54, w * 0.12, h * 0.28),
      Paint()..color = AppTheme.deepNavy.withValues(alpha: 0.75),
    );
    canvas.drawLine(
      Offset(w * 0.12, h * 0.84),
      Offset(w * 0.9, h * 0.84),
      line,
    );
    canvas.drawCircle(Offset(w * 0.18, h * 0.34), w * 0.035, line);
  }

  void _drawInterior(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(palette.accent, size);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.62),
      Paint()..color = palette.primary.withValues(alpha: 0.48),
    );
    canvas.drawLine(
      Offset(w * 0.12, h * 0.55),
      Offset(w * 0.88, h * 0.55),
      line,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, h * 0.42, w * 0.3, h * 0.18),
      Paint()..color = palette.accent.withValues(alpha: 0.8),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.58, h * 0.34, w * 0.16, h * 0.34),
      Paint()..color = Colors.white.withValues(alpha: 0.64),
    );
    canvas.drawCircle(
      Offset(w * 0.36, h * 0.28),
      w * 0.06,
      Paint()..color = AppTheme.gold.withValues(alpha: 0.7),
    );
  }

  void _drawPlan(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(Colors.white, size)
      ..color = Colors.white.withValues(alpha: 0.72);
    final rect = Rect.fromLTWH(w * 0.16, h * 0.2, w * 0.68, h * 0.58);
    canvas.drawRect(rect, line);
    canvas.drawLine(
      Offset(w * 0.48, h * 0.2),
      Offset(w * 0.48, h * 0.78),
      line,
    );
    canvas.drawLine(
      Offset(w * 0.16, h * 0.48),
      Offset(w * 0.84, h * 0.48),
      line,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.18, h * 0.14),
      line,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.54, h * 0.5, w * 0.2, h * 0.2),
      -math.pi / 2,
      math.pi / 2,
      false,
      line,
    );
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.28),
      w * 0.045,
      Paint()..color = palette.accent.withValues(alpha: 0.82),
    );
  }

  void _drawFacade(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(palette.accent, size);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, h * 0.18, w * 0.52, h * 0.68),
      Paint()..color = palette.primary.withValues(alpha: 0.62),
    );
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawRect(
          Rect.fromLTWH(
            w * (0.31 + col * 0.14),
            h * (0.28 + row * 0.12),
            w * 0.075,
            h * 0.065,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.68),
        );
      }
    }
    canvas.drawLine(
      Offset(w * 0.18, h * 0.87),
      Offset(w * 0.82, h * 0.87),
      line,
    );
    canvas.drawLine(
      Offset(w * 0.25, h * 0.18),
      Offset(w * 0.75, h * 0.18),
      line,
    );
  }

  void _drawMinimalHome(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(palette.accent, size);
    final house = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.36, w * 0.64, h * 0.34),
      Radius.circular(w * 0.035),
    );
    canvas.drawRRect(
      house,
      Paint()..color = palette.primary.withValues(alpha: 0.68),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.26, h * 0.46, w * 0.18, h * 0.12),
      Paint()..color = Colors.white.withValues(alpha: 0.74),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.56, h * 0.42, w * 0.14, h * 0.28),
      Paint()..color = AppTheme.deepNavy.withValues(alpha: 0.76),
    );
    canvas.drawLine(
      Offset(w * 0.18, h * 0.34),
      Offset(w * 0.82, h * 0.25),
      line,
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.22),
      w * 0.05,
      Paint()..color = AppTheme.gold.withValues(alpha: 0.75),
    );
  }

  void _drawProject(Canvas canvas, Size size, _ImagePalette palette) {
    final w = size.width;
    final h = size.height;
    final line = _linePaint(palette.accent, size);
    final tower = Path()
      ..moveTo(w * 0.28, h * 0.82)
      ..lineTo(w * 0.34, h * 0.25)
      ..lineTo(w * 0.66, h * 0.17)
      ..lineTo(w * 0.72, h * 0.82)
      ..close();
    canvas.drawPath(
      tower,
      Paint()..color = palette.primary.withValues(alpha: 0.68),
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(w * 0.34, h * (0.34 + i * 0.09)),
        Offset(w * 0.68, h * (0.28 + i * 0.09)),
        line,
      );
    }
    canvas.drawCircle(
      Offset(w * 0.28, h * 0.22),
      w * 0.045,
      Paint()..color = AppTheme.gold.withValues(alpha: 0.8),
    );
    canvas.drawLine(Offset(w * 0.2, h * 0.84), Offset(w * 0.8, h * 0.84), line);
  }

  Paint _linePaint(Color color, Size size) {
    return Paint()
      ..color = color.withValues(alpha: 0.86)
      ..strokeWidth = math.max(2, size.shortestSide * 0.008)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
  }

  _ImagePalette _palette(String key) {
    switch (key) {
      case 'interior_design':
        return const _ImagePalette(
          background: [Color(0xFF152238), Color(0xFF613C58)],
          primary: Color(0xFF88C0D0),
          accent: Color(0xFFF4C95D),
        );
      case 'blueprint_plan':
        return const _ImagePalette(
          background: [Color(0xFF063D68), Color(0xFF06101F)],
          primary: Color(0xFF1E89C8),
          accent: Color(0xFF51D6FF),
        );
      case 'building_facade':
        return const _ImagePalette(
          background: [Color(0xFF1C2938), Color(0xFF0D1420)],
          primary: Color(0xFF7B8EA4),
          accent: Color(0xFFF4C95D),
        );
      case 'minimalist_home':
        return const _ImagePalette(
          background: [Color(0xFF0E2337), Color(0xFF153D4C)],
          primary: Color(0xFFC8D4E6),
          accent: Color(0xFF40E6B8),
        );
      case 'rn_architect_project':
        return const _ImagePalette(
          background: [Color(0xFF071A2D), Color(0xFF2C1D4A)],
          primary: Color(0xFF51D6FF),
          accent: Color(0xFFF4C95D),
        );
      default:
        return const _ImagePalette(
          background: [Color(0xFF06101F), Color(0xFF0E4D82)],
          primary: Color(0xFF51D6FF),
          accent: Color(0xFFF4C95D),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _ArchitectureIllustrationPainter oldDelegate) {
    return oldDelegate.assetKey != assetKey;
  }
}

class _ImagePalette {
  const _ImagePalette({
    required this.background,
    required this.primary,
    required this.accent,
  });

  final List<Color> background;
  final Color primary;
  final Color accent;
}
