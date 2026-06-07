import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';
import 'package:scholarpath/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:scholarpath/shared/widgets/streak_banner.dart';

enum NotificationFilter { all, deadlines, matches, tips }

final notificationFilterProvider =
    StateProvider<NotificationFilter>((ref) => NotificationFilter.all);

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final filter = ref.watch(notificationFilterProvider);
    final filtered = _filter(notifications, filter);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
            child: Text(
              'Mark all read',
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: StreakBanner(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<NotificationFilter>(
              segments: const [
                ButtonSegment(value: NotificationFilter.all, label: Text('All')),
                ButtonSegment(
                  value: NotificationFilter.deadlines,
                  label: Text('Deadlines'),
                ),
                ButtonSegment(
                  value: NotificationFilter.matches,
                  label: Text('Matches'),
                ),
                ButtonSegment(value: NotificationFilter.tips, label: Text('Tips')),
              ],
              selected: {filter},
              onSelectionChanged: (s) =>
                  ref.read(notificationFilterProvider.notifier).state = s.first,
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No notifications',
                      style: AppTextStyles.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) =>
                        _NotificationTile(notification: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  List<AppNotification> _filter(
    List<AppNotification> list,
    NotificationFilter filter,
  ) {
    switch (filter) {
      case NotificationFilter.all:
        return list;
      case NotificationFilter.deadlines:
        return list
            .where((n) => n.type == NotificationType.deadline)
            .toList();
      case NotificationFilter.matches:
        return list.where((n) => n.type == NotificationType.match).toList();
      case NotificationFilter.tips:
        return list.where((n) => n.type == NotificationType.tip).toList();
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: notification.isRead
            ? AppColors.surface
            : AppColors.warningLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _iconColor().withValues(alpha: 0.15),
          child: Icon(_icon(), color: _iconColor(), size: 20),
        ),
        title: Text(
          notification.title,
          style: AppTextStyles.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(notification.body, style: AppTextStyles.bodySmall),
            const SizedBox(height: 4),
            Text(
              _timeAgo(notification.createdAt),
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  IconData _icon() {
    switch (notification.type) {
      case NotificationType.deadline:
        return Icons.notifications_active;
      case NotificationType.match:
        return Icons.star;
      case NotificationType.tip:
        return Icons.lightbulb;
      case NotificationType.activity:
        return Icons.school;
    }
  }

  Color _iconColor() {
    switch (notification.type) {
      case NotificationType.deadline:
        return AppColors.accent;
      case NotificationType.match:
        return AppColors.secondary;
      case NotificationType.tip:
        return AppColors.primary;
      case NotificationType.activity:
        return AppColors.success;
    }
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
