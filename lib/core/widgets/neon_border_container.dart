import 'package:flutter/material.dart';

import '../../app/theme.dart';

class NeonBorderContainer extends StatelessWidget {
  const NeonBorderContainer({
    super.key,
    required this.child,
    this.color = AppTheme.cyan,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 8,
    this.glow = true,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withValues(alpha: 0.75), width: 1.2),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.26),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
