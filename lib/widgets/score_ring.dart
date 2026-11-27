import 'package:flutter/material.dart';

import '../config/theme.dart';

/// Circular 0-100 score indicator.
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, this.size = 140});

  final int score;
  final double size;

  Color get _color {
    if (score >= 75) return AppColors.success;
    if (score >= 50) return Colors.amber;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final value = score.clamp(0, 100) / 100;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value,
              strokeWidth: 10,
              backgroundColor: AppColors.surfaceHigh,
              color: _color,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '/ 100',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
