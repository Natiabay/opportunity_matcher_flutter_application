import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NotificationType { deadline, match, tip, activity }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>((ref) {
  return NotificationsNotifier();
});

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier()
      : super([
          AppNotification(
            id: 'n1',
            title: 'Fulbright deadline in 5 days!',
            body: 'Don\'t forget to submit your application.',
            type: NotificationType.deadline,
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          AppNotification(
            id: 'n2',
            title: '3 new scholarships match your profile!',
            body: 'Check your personalized matches on the home screen.',
            type: NotificationType.match,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
            isRead: true,
          ),
          AppNotification(
            id: 'n3',
            title: 'DAAD application window opens tomorrow',
            body: 'Prepare your documents ahead of time.',
            type: NotificationType.deadline,
            createdAt: DateTime.now().subtract(const Duration(days: 2)),
            isRead: true,
          ),
          AppNotification(
            id: 'n4',
            title: 'Tip: Tailor your personal statement',
            body: 'Customize each essay to the specific opportunity.',
            type: NotificationType.tip,
            createdAt: DateTime.now().subtract(const Duration(days: 3)),
            isRead: true,
          ),
        ]);

  void markAllRead() {
    state = [
      for (final n in state) AppNotification(
        id: n.id,
        title: n.title,
        body: n.body,
        type: n.type,
        createdAt: n.createdAt,
        isRead: true,
      ),
    ];
  }
}

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((n) => !n.isRead).length;
});
