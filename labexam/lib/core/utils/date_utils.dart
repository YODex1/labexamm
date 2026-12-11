import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

abstract final class AppDateUtils {
  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _shortWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime today() => dateOnly(DateTime.now());

  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static String greeting(DateTime now) {
    if (now.hour < 5) return 'Good night';
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String monthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  static String monthShort(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.year}';

  static String weekdayLong(DateTime date) =>
      _weekdays[(date.weekday - 1) % 7];

  static String weekdayShort(DateTime date) =>
      _shortWeekdays[(date.weekday - 1) % 7];

  static String fullDate(DateTime date) =>
      '${weekdayLong(date)}, ${_months[date.month - 1]} ${date.day}';

  static String shortDate(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.day}';

  static String numericDate(DateTime date) =>
      '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';

  static String clock(DateTime date) {
    final String hour = (date.hour % 12 == 0 ? 12 : date.hour % 12)
        .toString();
    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  static String clockCompact(DateTime date) {
    final String hour = (date.hour % 12 == 0 ? 12 : date.hour % 12)
        .toString();
    final String minute = date.minute.toString().padLeft(2, '0');
    final String period = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  static String timeOfDay(
    BuildContext context,
    TimeOfDay time, {
    bool alwaysUse24HourFormat = false,
  }) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      time,
      alwaysUse24HourFormat:
          alwaysUse24HourFormat ||
          MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  static String reminderOffsetLabel(int minutes) {
    if (minutes <= 0) return 'At due time';
    if (minutes < 60) return '$minutes min before';
    if (minutes == 60) return '1 hour before';
    if (minutes < 1440) return '${minutes ~/ 60} hours before';
    if (minutes == 1440) return '1 day before';
    return '${minutes ~/ 1440} days before';
  }

  static String dueLabel(DateTime due, {DateTime? reference}) {
    final DateTime now = reference ?? DateTime.now();
    final DateTime day = dateOnly(due);
    final DateTime today = dateOnly(now);
    final int difference = day.difference(today).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    if (difference > 1 && difference < 7) return weekdayLong(day);
    if (due.year == now.year) return shortDate(due);
    return numericDate(due);
  }

  static String dueWithTime(DateTime due, {DateTime? reference}) =>
      '${dueLabel(due, reference: reference)}, ${clock(due)}';

  static String dueWithTimeCompact(DateTime due, {DateTime? reference}) =>
      '${dueLabel(due, reference: reference)} · ${clock(due)}';

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static DateTime endOfMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0, 23, 59, 59, 999);

  static DateTime addMonths(DateTime date, int months) =>
      DateTime(date.year, date.month + months, 1);

  /// First cell of a month grid, aligned to the configured first weekday.
  static DateTime gridStart(DateTime month, {required bool weekStartsMonday}) {
    final int firstWeekday = weekStartsMonday
        ? DateTime.monday
        : DateTime.sunday;
    final DateTime first = DateTime(month.year, month.month, 1);
    final int delta = (first.weekday - firstWeekday + 7) % 7;
    return first.subtract(Duration(days: delta));
  }

  static String dayNumber(int day) => DateFormat('d').format(DateTime(2024, 1, day));

  static String weekdayShortFromIndex(int weekday) =>
      _shortWeekdays[(weekday - 1) % 7];
}
