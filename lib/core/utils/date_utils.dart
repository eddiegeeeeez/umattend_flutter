import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Date/time formatting utilities
class DateUtils {
  DateUtils._();

  static final DateFormat _dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateTimeFormat = DateFormat('MMM dd, yyyy • hh:mm a');
  static final DateFormat _shortDateFormat = DateFormat('MMM dd');

  static String formatDate(DateTime date) => _dateFormat.format(date);
  static String formatTime(DateTime date) => _timeFormat.format(date);
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  static String formatDateRange(DateTime start, DateTime end) {
    final startStr = _dateTimeFormat.format(start);
    final endStr = _timeFormat.format(end);
    return '$startStr - $endStr';
  }

  static String timeAgo(DateTime date) => timeago.format(date);

  /// Returns a human-readable duration string
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    return '${duration.inMinutes}m';
  }
}
