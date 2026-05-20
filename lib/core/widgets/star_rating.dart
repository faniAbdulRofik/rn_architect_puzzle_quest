import 'package:flutter/material.dart';

import '../../app/theme.dart';

class StarRating extends StatelessWidget {
  const StarRating({super.key, required this.stars, this.size = 18});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final filled = index < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: filled ? AppTheme.gold : Colors.white38,
          size: size,
        );
      }),
    );
  }
}
