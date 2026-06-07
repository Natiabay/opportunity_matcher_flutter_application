import 'package:flutter/material.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';

class OpportunityTypeBadge extends StatelessWidget {
  const OpportunityTypeBadge({
    super.key,
    required this.type,
    this.compact = false,
  });

  final OpportunityType type;
  final bool compact;

  (Color, Color) _colors() {
    switch (type) {
      case OpportunityType.scholarship:
        return (AppColors.typeScholarshipLight, AppColors.typeScholarship);
      case OpportunityType.fellowship:
        return (AppColors.typeFellowshipLight, AppColors.typeFellowship);
      case OpportunityType.internship:
        return (AppColors.typeInternshipLight, AppColors.typeInternship);
      case OpportunityType.summerCamp:
        return (AppColors.typeSummerCampLight, AppColors.typeSummerCamp);
      case OpportunityType.conference:
        return (AppColors.typeConferenceLight, AppColors.typeConference);
      case OpportunityType.research:
        return (AppColors.typeResearchLight, AppColors.typeResearch);
    }
  }

  String _label() {
    switch (type) {
      case OpportunityType.scholarship:
        return 'Scholarship';
      case OpportunityType.fellowship:
        return 'Fellowship';
      case OpportunityType.internship:
        return 'Internship';
      case OpportunityType.summerCamp:
        return 'Summer Camp';
      case OpportunityType.conference:
        return 'Conference';
      case OpportunityType.research:
        return 'Research';
    }
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Text(
        _label(),
        style: (compact ? AppTextStyles.labelMedium : AppTextStyles.labelLarge)
            .copyWith(
          color: fg,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
