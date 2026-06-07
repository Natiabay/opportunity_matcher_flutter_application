import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDeadline(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String daysUntilLabel(DateTime deadline) {
    final days = deadline.difference(DateTime.now()).inDays;
    if (days < 0) return 'Closed';
    if (days == 0) return 'Today!';
    if (days == 1) return '1 day left';
    if (days < 7) return '$days days left';
    if (days < 30) return '${(days / 7).floor()} weeks left';
    return '${(days / 30).floor()} months left';
  }
}
