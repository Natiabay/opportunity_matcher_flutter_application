import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ApplicationStatus {
  researching,
  applied,
  interview,
  awaitingResult,
  accepted,
  rejected,
}

class TrackedApplication {
  const TrackedApplication({
    required this.id,
    required this.opportunityId,
    required this.title,
    required this.organization,
    required this.status,
    this.deadline,
    this.appliedDate,
  });

  final String id;
  final String opportunityId;
  final String title;
  final String organization;
  final ApplicationStatus status;
  final DateTime? deadline;
  final DateTime? appliedDate;

  String get statusLabel {
    switch (status) {
      case ApplicationStatus.researching:
        return 'Researching';
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.awaitingResult:
        return 'Awaiting Result';
      case ApplicationStatus.accepted:
        return 'Accepted';
      case ApplicationStatus.rejected:
        return 'Rejected';
    }
  }
}

final trackedApplicationsProvider =
    Provider<List<TrackedApplication>>((ref) => _mockApplications);

final _mockApplications = [
  TrackedApplication(
    id: 'app-1',
    opportunityId: 'opp-1',
    title: 'Fulbright Foreign Student Program 2026',
    organization: 'U.S. Department of State',
    status: ApplicationStatus.applied,
    deadline: DateTime.now().add(const Duration(days: 5)),
    appliedDate: DateTime.now().subtract(const Duration(days: 10)),
  ),
  TrackedApplication(
    id: 'app-2',
    opportunityId: 'opp-2',
    title: 'DAAD EPOS Postgraduate Courses',
    organization: 'DAAD Germany',
    status: ApplicationStatus.researching,
    deadline: DateTime.now().add(const Duration(days: 12)),
  ),
  TrackedApplication(
    id: 'app-3',
    opportunityId: 'opp-3',
    title: 'Chevening Scholarships',
    organization: 'UK Government',
    status: ApplicationStatus.interview,
    deadline: DateTime.now().add(const Duration(days: 21)),
    appliedDate: DateTime.now().subtract(const Duration(days: 30)),
  ),
  TrackedApplication(
    id: 'app-4',
    opportunityId: 'opp-4',
    title: 'African Union Internship',
    organization: 'African Union',
    status: ApplicationStatus.awaitingResult,
    appliedDate: DateTime.now().subtract(const Duration(days: 14)),
  ),
  TrackedApplication(
    id: 'app-5',
    opportunityId: 'opp-5',
    title: 'Mastercard Foundation Scholars',
    organization: 'Mastercard Foundation',
    status: ApplicationStatus.accepted,
    appliedDate: DateTime.now().subtract(const Duration(days: 60)),
  ),
  TrackedApplication(
    id: 'app-6',
    opportunityId: 'opp-6',
    title: 'ETH Zurich Summer Fellowship',
    organization: 'ETH Zurich',
    status: ApplicationStatus.rejected,
    appliedDate: DateTime.now().subtract(const Duration(days: 45)),
  ),
];
