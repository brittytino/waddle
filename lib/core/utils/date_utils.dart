import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayShortFormat = DateFormat('MMM d');
  static final DateFormat _displayFullFormat = DateFormat('EEEE, MMMM d, yyyy');
  static final DateFormat _dayOfWeekFormat = DateFormat('EEE');

  /// Formats a DateTime as YYYY-MM-DD for database storage.
  static String toIsoDate(DateTime date) {
    return _isoFormat.format(date);
  }

  /// Parses YYYY-MM-DD from database storage into DateTime.
  static DateTime fromIsoDate(String isoDate) {
    return _isoFormat.parseStrict(isoDate);
  }

  /// Returns today's date formatted as YYYY-MM-DD.
  static String get todayIso => toIsoDate(DateTime.now());

  /// Returns yesterday's date formatted as YYYY-MM-DD.
  static String get yesterdayIso =>
      toIsoDate(DateTime.now().subtract(const Duration(days: 1)));

  /// Checks if a YYYY-MM-DD string is today.
  static bool isToday(String isoDate) => isoDate == todayIso;

  /// Checks if a YYYY-MM-DD string is yesterday.
  static bool isYesterday(String isoDate) => isoDate == yesterdayIso;

  /// Formats YYYY-MM-DD into a human-readable string like "Jul 26" or "Today".
  static String formatRelative(String isoDate) {
    if (isToday(isoDate)) return 'Today';
    if (isYesterday(isoDate)) return 'Yesterday';
    final dt = fromIsoDate(isoDate);
    return _displayShortFormat.format(dt);
  }

  /// Formats a date to full display format e.g. "Sunday, July 26, 2026".
  static String formatFull(DateTime date) {
    return _displayFullFormat.format(date);
  }

  /// Formats YYYY-MM-DD into "Today", "Yesterday", or "MMM d".
  static String formatFriendly(String isoDate) {
    if (isToday(isoDate)) return 'Today';
    if (isYesterday(isoDate)) return 'Yesterday';
    try {
      final dt = fromIsoDate(isoDate);
      return _displayShortFormat.format(dt);
    } catch (e) {
      debugPrint('Error parsing date in formatFriendly: $e');
      return isoDate;
    }
  }

  /// Returns day of week e.g. "Sun", "Mon".
  static String getDayOfWeek(String isoDate) {
    return _dayOfWeekFormat.format(fromIsoDate(isoDate));
  }

  /// Generates an ordered list of ISO dates between startDate and endDate inclusive.
  static List<String> generateDateRange(String startIso, String endIso) {
    final start = fromIsoDate(startIso);
    final end = fromIsoDate(endIso);
    final List<String> result = [];
    DateTime current = start;
    while (!current.isAfter(end)) {
      result.add(toIsoDate(current));
      current = current.add(const Duration(days: 1));
    }
    return result;
  }

  /// Returns number of days between two ISO date strings (end - start).
  static int differenceInDays(String startIso, String endIso) {
    try {
      final start = fromIsoDate(startIso);
      final end = fromIsoDate(endIso);
      return end.difference(start).inDays;
    } catch (e) {
      debugPrint('Error parsing date in differenceInDays: $e');
      return 0;
    }
  }
}
