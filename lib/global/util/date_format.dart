import 'package:intl/intl.dart' as intl;

class AppDateFormat {
  static String dmySlash(DateTime date) {
    return intl.DateFormat("dd/MM/yyyy").format(date);
  }

  // Sept 12, 2025 — 10:42 AM
  static String longDateWithTime(DateTime date) {
    final datePart = intl.DateFormat("MMM dd, yyyy").format(date);
    final timePart = intl.DateFormat("hh:mm a").format(date);
    return '$datePart — $timePart';
  }

  // Dec 31, 2026
  static String date(DateTime date) {
    final datePart = intl.DateFormat("MMM dd, yyyy").format(date);
    return datePart;
  }

  // January 1, 2026
  static String date2(DateTime date) {
    final datePart = intl.DateFormat("MMMM dd, yyyy").format(date);
    return datePart;
  }

  // 23/08/25 00:33:32
  static String shortDateWithTime(DateTime date) {
    final datePart = intl.DateFormat("dd/MM/yy").format(date);
    final timePart = intl.DateFormat("HH:mm:ss").format(date);
    return '$datePart $timePart';
  }

  // 23/08/25
  static String shortDate(DateTime date) {
    return intl.DateFormat("dd/MM/yy").format(date);
  }

  // 24th October, 2026
  static String longDate(DateTime date) {
    final day = date.day;
    final suffix = _getDaySuffix(day);
    final monthYear = intl.DateFormat("MMMM, yyyy").format(date);
    return '$day$suffix $monthYear';
  }

  // 23-Oct-25
  static String shortDateDash(DateTime date) {
    return intl.DateFormat("dd-MMM-yy").format(date);
  }

  static String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  // 31-Jan-2025
  static String dmyDash(DateTime date) {
    return intl.DateFormat("dd-MMM-yyyy").format(date);
  }

  // 01 Jan 2026
  static String dmySpace(DateTime date) {
    return intl.DateFormat("dd MMM yyyy").format(date);
  }
}
