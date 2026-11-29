import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AudioWaveformWidget extends StatelessWidget {
  final bool isHighlighted;

  const AudioWaveformWidget({super.key, this.isHighlighted = false});

  static const List<double> _barHeights = [18, 30, 44, 24, 54, 38, 48, 28, 18];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_barHeights.length, (index) {
          final isEdge = index == 0 || index == _barHeights.length - 1;
          final color = isEdge
              ? AppColors.bannerEnd
              : (isHighlighted ? AppColors.danger : AppColors.primary);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3.5),
            width: 6,
            height: _barHeights[index],
            decoration: BoxDecoration(
              color: color.withValues(alpha: isEdge ? 0.65 : 1),
              borderRadius: BorderRadius.circular(12),
            ),
          );
        }),
      ),
    );
  }
}
