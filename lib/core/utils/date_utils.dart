import 'package:intl/intl.dart';

/// Date helpers. Dates are stored in SQLite as ISO `yyyy-MM-dd` text because
/// that format sorts and compares correctly as a plain string.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _db = DateFormat('yyyy-MM-dd');
  static final DateFormat _display = DateFormat('d MMMM yyyy');
  static final DateFormat _tile = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _weekday = DateFormat('E');

  /// Strips the time part (local midnight).
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String toDbDate(DateTime d) => _db.format(d);

  static DateTime fromDbDate(String s) => dateOnly(_db.parse(s));

  /// "18 August 2026"
  static String displayDate(DateTime d) => _display.format(d);

  /// "Tue, 18 Aug 2026"
  static String tileDate(DateTime d) => _tile.format(d);

  /// "Tue"
  static String weekday(DateTime d) => _weekday.format(d);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
