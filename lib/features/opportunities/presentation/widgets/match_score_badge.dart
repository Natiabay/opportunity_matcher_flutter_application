import 'package:flutter/material.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';

class MatchScoreBadge extends StatelessWidget {
  const MatchScoreBadge({
    super.key,
    required this.score,
    this.compact = false,
  });

  final double score;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome,
            size: compact ? 12 : 14,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 4),
          Text(
            '${score.round()}% match',
            style: (compact ? AppTextStyles.labelMedium : AppTextStyles.labelLarge)
                .copyWith(
              color: AppColors.primaryDark,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
