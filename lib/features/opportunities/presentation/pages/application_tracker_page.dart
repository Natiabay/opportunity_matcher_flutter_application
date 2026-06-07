import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/applications/presentation/providers/tracker_provider.dart';
import 'package:scholarpath/shared/widgets/sp_empty_state.dart';

class ApplicationTrackerPage extends ConsumerWidget {
  const ApplicationTrackerPage({super.key});

  static const _columns = [
    (ApplicationStatus.researching, AppColors.textSecondary),
    (ApplicationStatus.applied, AppColors.secondary),
    (ApplicationStatus.interview, AppColors.accent),
    (ApplicationStatus.awaitingResult, AppColors.info),
    (ApplicationStatus.accepted, AppColors.success),
    (ApplicationStatus.rejected, AppColors.error),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(trackedApplicationsProvider);
    final accepted =
        applications.where((a) => a.status == ApplicationStatus.accepted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Tracker'),
        actions: [
          IconButton(icon: const Icon(Icons.timeline), onPressed: () {}),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${applications.length} applications — $accepted acceptance${accepted == 1 ? '' : 's'}',
              style: AppTextStyles.titleMedium,
            ),
          ),
          if (applications.isEmpty)
            const Expanded(
              child: SPEmptyState(
                icon: Icons.track_changes,
                title: 'No tracked applications',
                message: 'Start tracking applications from opportunity details.',
              ),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _columns.map((col) {
                    final (status, color) = col;
                    final cards = applications
                        .where((a) => a.status == status)
                        .toList();
                    return _KanbanColumn(
                      title: cards.isNotEmpty
                          ? '${_statusLabel(status)} (${cards.length})'
                          : _statusLabel(status),
                      color: color,
                      applications: cards,
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  String _statusLabel(ApplicationStatus status) {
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

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.title,
    required this.color,
    required this.applications,
  });

  final String title;
  final Color color;
  final List<TrackedApplication> applications;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              title,
              style: AppTextStyles.titleMedium.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 8),
          ...applications.map(
            (app) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (app.status == ApplicationStatus.accepted)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text('🎉', style: TextStyle(fontSize: 18)),
                      ),
                    Text(
                      app.title,
                      style: AppTextStyles.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      app.organization,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (app.deadline != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Due: ${_formatDate(app.deadline!)}',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
