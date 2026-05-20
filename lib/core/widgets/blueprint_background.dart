import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

class BlueprintBackground extends StatelessWidget {
  const BlueprintBackground({
    super.key,
    required this.child,
    this.showGlow = true,
  });

  final Widget child;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.deepNavy, AppTheme.navy, Color(0xFF082445)],
        ),
      ),
      child: CustomPaint(
        painter: _BlueprintGridPainter(showGlow: showGlow),
        child: child,
      ),
    );
  }
}

class _BlueprintGridPainter extends CustomPainter {
  const _BlueprintGridPainter({required this.showGlow});

  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    final majorPaint = Paint()
      ..color = AppTheme.cyan.withValues(alpha: 0.09)
      ..strokeWidth = 1.2;
    final diagonalPaint = Paint()
      ..color = AppTheme.gold.withValues(alpha: 0.06)
      ..strokeWidth = 1;

    for (var x = 0.0; x <= size.width; x += 24) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        x % 96 == 0 ? majorPaint : minorPaint,
      );
    }
    for (var y = 0.0; y <= size.height; y += 24) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        y % 96 == 0 ? majorPaint : minorPaint,
      );
    }

    for (var i = -size.height; i < size.width; i += 180) {
      canvas.drawLine(
        Offset(i.toDouble(), size.height),
        Offset(i + size.height, 0),
        diagonalPaint,
      );
    }

    final blueprintPaint = Paint()
      ..color = AppTheme.cyan.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rect = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.16,
      size.width * 0.55,
      size.height * 0.32,
    );
    canvas.drawRect(rect, blueprintPaint);
    canvas.drawLine(rect.topLeft, rect.bottomRight, blueprintPaint);
    canvas.drawLine(rect.topRight, rect.bottomLeft, blueprintPaint);

    final compassCenter = Offset(size.width * 0.84, size.height * 0.18);
    canvas.drawCircle(compassCenter, 34, blueprintPaint);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        compassCenter,
        compassCenter + Offset(math.cos(angle) * 34, math.sin(angle) * 34),
        blueprintPaint,
      );
    }

    if (!showGlow) {
      return;
    }
    final glowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [AppTheme.cyan.withValues(alpha: 0.22), Colors.transparent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.15, size.height * 0.05),
              radius: size.width * 0.7,
            ),
          );
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _BlueprintGridPainter oldDelegate) {
    return oldDelegate.showGlow != showGlow;
  }
}
