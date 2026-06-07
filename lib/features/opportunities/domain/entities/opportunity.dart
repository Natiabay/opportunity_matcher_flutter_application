import 'package:cloud_firestore/cloud_firestore.dart';

enum OpportunityType {
  scholarship,
  fellowship,
  internship,
  summerCamp,
  conference,
  research;

  static OpportunityType fromString(String value) {
    return OpportunityType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => OpportunityType.scholarship,
    );
  }
}

enum FundingType {
  full,
  partial,
  stipend,
  none;

  static FundingType fromString(String value) {
    return FundingType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => FundingType.none,
    );
  }
}

enum DeadlineUrgency {
  urgent,
  soon,
  safe,
  closed,
}

class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.organization,
    required this.country,
    required this.countryCode,
    required this.type,
    required this.fundingType,
    required this.degreeLevel,
    required this.description,
    required this.requirements,
    required this.benefits,
    required this.deadline,
    required this.applicationUrl,
    required this.sourceUrl,
    this.officialDescription,
    this.applicationGuidance,
    this.authenticityScore,
    this.aggregatorSource,
    this.logoUrl,
    this.coverImageUrl,
    this.isActive = true,
    this.isEthiopian = false,
    this.tags = const [],
    required this.createdAt,
    this.matchScore,
    this.viewCount = 0,
  });

  final String id;
  final String title;
  final String organization;
  final String country;
  final String countryCode;
  final OpportunityType type;
  final FundingType fundingType;
  final List<String> degreeLevel;
  final String description;
  final List<String> requirements;
  final List<String> benefits;
  final DateTime deadline;
  final String applicationUrl;
  final String sourceUrl;
  final String? officialDescription;
  final String? applicationGuidance;
  final double? authenticityScore;
  final String? aggregatorSource;
  final String? logoUrl;
  final String? coverImageUrl;
  final bool isActive;
  final bool isEthiopian;
  final List<String> tags;
  final DateTime createdAt;
  final double? matchScore;
  final int viewCount;

  DeadlineUrgency get deadlineUrgency {
    final daysLeft = deadline.difference(DateTime.now()).inDays;
    if (daysLeft < 0) return DeadlineUrgency.closed;
    if (daysLeft <= 7) return DeadlineUrgency.urgent;
    if (daysLeft <= 30) return DeadlineUrgency.soon;
    return DeadlineUrgency.safe;
  }

  int get daysUntilDeadline => deadline.difference(DateTime.now()).inDays;

  String get deadlineLabel {
    final days = daysUntilDeadline;
    if (days < 0) return 'Closed';
    if (days == 0) return 'Today!';
    if (days == 1) return '1 day left';
    if (days < 7) return '$days days left';
    if (days < 30) return '${(days / 7).floor()} weeks left';
    return '${(days / 30).floor()} months left';
  }

  String get fundingLabel {
    switch (fundingType) {
      case FundingType.full:
        return 'Full Funding';
      case FundingType.partial:
        return 'Partial Funding';
      case FundingType.stipend:
        return 'Stipend';
      case FundingType.none:
        return 'Self-funded';
    }
  }

  String get displayDescription => officialDescription ?? description;

  factory Opportunity.fromFirestore(
    Map<String, dynamic> data, {
    String? id,
  }) {
    return Opportunity(
      id: id ?? data['id'] as String? ?? '',
      title: data['title'] as String? ?? '',
      organization: data['organization'] as String? ?? '',
      country: data['country'] as String? ?? '',
      countryCode: data['countryCode'] as String? ?? '',
      type: OpportunityType.fromString(data['type'] as String? ?? 'scholarship'),
      fundingType: FundingType.fromString(
        data['fundingType'] as String? ?? 'none',
      ),
      degreeLevel: _parseStringList(data['degreeLevel']),
      description: data['description'] as String? ?? '',
      requirements: _parseStringList(data['requirements']),
      benefits: _parseStringList(data['benefits']),
      deadline: _parseDateTime(data['deadline']),
      applicationUrl: data['applicationUrl'] as String? ?? '',
      sourceUrl: data['sourceUrl'] as String? ?? '',
      officialDescription: data['officialDescription'] as String?,
      applicationGuidance: data['applicationGuidance'] as String?,
      authenticityScore: (data['authenticityScore'] as num?)?.toDouble(),
      aggregatorSource: data['aggregatorSource'] as String?,
      logoUrl: data['logoUrl'] as String?,
      coverImageUrl: data['coverImageUrl'] as String?,
      isActive: data['isActive'] as bool? ?? true,
      isEthiopian: data['isEthiopian'] as bool? ?? false,
      tags: _parseStringList(data['tags']),
      createdAt: _parseDateTime(data['createdAt']),
      matchScore: (data['matchScore'] as num?)?.toDouble(),
      viewCount: data['viewCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'country': country,
      'countryCode': countryCode,
      'type': type.name,
      'fundingType': fundingType.name,
      'degreeLevel': degreeLevel,
      'description': description,
      'requirements': requirements,
      'benefits': benefits,
      'deadline': Timestamp.fromDate(deadline),
      'applicationUrl': applicationUrl,
      'sourceUrl': sourceUrl,
      if (officialDescription != null) 'officialDescription': officialDescription,
      if (applicationGuidance != null) 'applicationGuidance': applicationGuidance,
      if (authenticityScore != null) 'authenticityScore': authenticityScore,
      if (aggregatorSource != null) 'aggregatorSource': aggregatorSource,
      if (logoUrl != null) 'logoUrl': logoUrl,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      'isActive': isActive,
      'isEthiopian': isEthiopian,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      if (matchScore != null) 'matchScore': matchScore,
      'viewCount': viewCount,
    };
  }

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    return Opportunity(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      organization: json['organization'] as String? ?? '',
      country: json['country'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      type: OpportunityType.fromString(json['type'] as String? ?? 'scholarship'),
      fundingType: FundingType.fromString(
        json['fundingType'] as String? ?? 'none',
      ),
      degreeLevel: _parseStringList(json['degreeLevel']),
      description: json['description'] as String? ?? '',
      requirements: _parseStringList(json['requirements']),
      benefits: _parseStringList(json['benefits']),
      deadline: DateTime.parse(json['deadline'] as String),
      applicationUrl: json['applicationUrl'] as String? ?? '',
      sourceUrl: json['sourceUrl'] as String? ?? '',
      officialDescription: json['officialDescription'] as String?,
      applicationGuidance: json['applicationGuidance'] as String?,
      authenticityScore: (json['authenticityScore'] as num?)?.toDouble(),
      aggregatorSource: json['aggregatorSource'] as String?,
      logoUrl: json['logoUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isEthiopian: json['isEthiopian'] as bool? ?? false,
      tags: _parseStringList(json['tags']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      matchScore: (json['matchScore'] as num?)?.toDouble(),
      viewCount: json['viewCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'country': country,
      'countryCode': countryCode,
      'type': type.name,
      'fundingType': fundingType.name,
      'degreeLevel': degreeLevel,
      'description': description,
      'requirements': requirements,
      'benefits': benefits,
      'deadline': deadline.toIso8601String(),
      'applicationUrl': applicationUrl,
      'sourceUrl': sourceUrl,
      if (officialDescription != null) 'officialDescription': officialDescription,
      if (applicationGuidance != null) 'applicationGuidance': applicationGuidance,
      if (authenticityScore != null) 'authenticityScore': authenticityScore,
      if (aggregatorSource != null) 'aggregatorSource': aggregatorSource,
      if (logoUrl != null) 'logoUrl': logoUrl,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      'isActive': isActive,
      'isEthiopian': isEthiopian,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      if (matchScore != null) 'matchScore': matchScore,
      'viewCount': viewCount,
    };
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
