import 'package:scholarpath/features/opportunities/domain/entities/opportunity.dart';
import 'package:scholarpath/features/profile/domain/entities/user_profile.dart';

class MatchService {
  MatchService._();

  static double score(UserProfile? user, Opportunity opportunity) {
    if (user == null || user.profile == null) return 0;

    var score = 50.0;
    final prefs = user.preferences;
    final profile = user.profile!;

    if (prefs != null) {
      final typeLabel = _typeLabel(opportunity.type);
      if (prefs.opportunityTypes.any(
        (t) => t.toLowerCase().contains(typeLabel.toLowerCase()),
      )) {
        score += 15;
      }

      if (prefs.preferredCountries.contains(opportunity.country)) {
        score += 15;
      }

      if (opportunity.isEthiopian && prefs.includeEthiopian) {
        score += 10;
      }

      if (opportunity.degreeLevel.any(
        (d) => prefs.degreeTargets.any(
          (t) => d.toLowerCase().contains(t.toLowerCase()),
        ),
      )) {
        score += 10;
      }
    }

    if (profile.fieldOfStudy != null &&
        (opportunity.description.toLowerCase().contains(
              profile.fieldOfStudy!.toLowerCase(),
            ) ||
            opportunity.tags.any(
              (t) => t.toLowerCase().contains(
                    profile.fieldOfStudy!.toLowerCase(),
                  ),
            ))) {
      score += 10;
    }

    if (user.cvUrl != null && user.cvUrl!.isNotEmpty) {
      score += 5;
    }

    return score.clamp(0, 100);
  }

  static String _typeLabel(OpportunityType type) {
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
        return 'Conference Grant';
      case OpportunityType.research:
        return 'Research Position';
    }
  }

  static List<Opportunity> withScores(
    UserProfile? user,
    List<Opportunity> opportunities,
  ) {
    return opportunities
        .map(
          (o) => Opportunity(
            id: o.id,
            title: o.title,
            organization: o.organization,
            country: o.country,
            countryCode: o.countryCode,
            type: o.type,
            fundingType: o.fundingType,
            degreeLevel: o.degreeLevel,
            description: o.description,
            requirements: o.requirements,
            benefits: o.benefits,
            deadline: o.deadline,
            applicationUrl: o.applicationUrl,
            sourceUrl: o.sourceUrl,
            officialDescription: o.officialDescription,
            applicationGuidance: o.applicationGuidance,
            authenticityScore: o.authenticityScore,
            aggregatorSource: o.aggregatorSource,
            logoUrl: o.logoUrl,
            coverImageUrl: o.coverImageUrl,
            isActive: o.isActive,
            isEthiopian: o.isEthiopian,
            tags: o.tags,
            createdAt: o.createdAt,
            matchScore: score(user, o),
            viewCount: o.viewCount,
          ),
        )
        .toList();
  }
}
