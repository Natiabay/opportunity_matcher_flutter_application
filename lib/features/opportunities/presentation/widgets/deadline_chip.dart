import 'package:flutter/material.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/core/utils/date_utils.dart';
import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';

class DeadlineChip extends StatelessWidget {
  const DeadlineChip({
    super.key,
    required this.deadline,
    this.showDate = false,
    this.compact = false,
  });

  final DateTime deadline;
  final bool showDate;
  final bool compact;

  Color _backgroundColor(DeadlineUrgency urgency) {
    switch (urgency) {
      case DeadlineUrgency.urgent:
      case DeadlineUrgency.closed:
        return AppColors.urgentDeadline;
      case DeadlineUrgency.soon:
        return AppColors.soonDeadline;
      case DeadlineUrgency.safe:
        return AppColors.safeDeadline;
    }
  }

  DeadlineUrgency _urgency() {
    final daysLeft = deadline.difference(DateTime.now()).inDays;
    if (daysLeft < 0) return DeadlineUrgency.closed;
    if (daysLeft <= 7) return DeadlineUrgency.urgent;
    if (daysLeft <= 30) return DeadlineUrgency.soon;
    return DeadlineUrgency.safe;
  }

  @override
  Widget build(BuildContext context) {
    final urgency = _urgency();
    final label = showDate
        ? 'Closes ${AppDateUtils.formatDeadline(deadline)}'
        : AppDateUtils.daysUntilLabel(deadline);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor(urgency),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (urgency == DeadlineUrgency.urgent) ...[
            const Icon(Icons.access_time, size: 12, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: (compact ? AppTextStyles.labelMedium : AppTextStyles.labelLarge)
                .copyWith(color: Colors.white, fontSize: compact ? 11 : 12),
          ),
        ],
      ),
    );
  }
}
