import 'package:intl/intl.dart';

/// The current time. Tests replace it.
DateTime Function() clock = DateTime.now;

final _iso = DateFormat('yyyy-MM-dd');

String isoOf(DateTime d) => _iso.format(d);
DateTime dateOf(String iso) => _iso.parseStrict(iso);
String get todayIso => isoOf(clock());

/// Calendar arithmetic that is safe across daylight-saving changes.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

String friendlyDate(String iso) {
  final days = daysBetween(dateOf(iso), clock());
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  return DateFormat(dateOf(iso).year == clock().year ? 'EEE d MMM' : 'd MMM yyyy').format(dateOf(iso));
}
