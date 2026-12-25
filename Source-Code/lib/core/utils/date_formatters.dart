import 'package:intl/intl.dart';

abstract final class DateFormatters {
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _timeOnly = DateFormat('h:mm a');

  static String shortDate(DateTime date) => _shortDate.format(date.toLocal());

  static String dateTime(DateTime date) => _dateTime.format(date.toLocal());

  static String timeOnly(DateTime date) => _timeOnly.format(date.toLocal());

  static String daysUntilLabel(DateTime target, {DateTime? now}) {
    final base = now ?? DateTime.now();
    final today = DateTime(base.year, base.month, base.day);
    final goal = DateTime(target.year, target.month, target.day);
    final diff = goal.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff > 1) return 'In $diff days';
    if (diff == -1) return 'Yesterday';
    return '${diff.abs()} days ago';
  }
}
