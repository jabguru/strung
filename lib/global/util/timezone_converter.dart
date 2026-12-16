/// Utility class for converting DateTime between GMT/UTC and local device timezone.
///
/// Usage:
/// ```dart
/// // Convert GMT to local
/// final gmtDate = DateTime.parse('2024-01-15T10:30:00Z');
/// final localDate = TimezoneConverter.gmtToLocal(gmtDate);
///
/// // Convert local to GMT
/// final localDate = DateTime.now();
/// final gmtDate = TimezoneConverter.localToGmt(localDate);
///
/// // Format with timezone
/// final formatted = TimezoneConverter.formatWithTimezone(localDate);
/// // Output: "2024-01-15 10:30:00 GMT+1"
/// ```
class TimezoneConverter {
  TimezoneConverter._();

  /// Converts a GMT/UTC DateTime to the device's local timezone.
  ///
  /// If the input DateTime is already in local time, it returns as-is.
  /// If the input is in UTC, it converts to local timezone.
  static DateTime gmtToLocal(DateTime gmtDateTime) {
    if (gmtDateTime.isUtc) {
      return gmtDateTime.toLocal();
    }
    // If it's not marked as UTC but is actually GMT, treat it as UTC
    return DateTime.utc(
      gmtDateTime.year,
      gmtDateTime.month,
      gmtDateTime.day,
      gmtDateTime.hour,
      gmtDateTime.minute,
      gmtDateTime.second,
      gmtDateTime.millisecond,
      gmtDateTime.microsecond,
    ).toLocal();
  }

  /// Converts a local DateTime to GMT/UTC timezone.
  static DateTime localToGmt(DateTime localDateTime) {
    return localDateTime.toUtc();
  }

  /// Returns the timezone offset of the device in hours.
  ///
  /// Example: GMT+1 returns 1, GMT-5 returns -5
  static int getTimezoneOffsetHours() {
    final now = DateTime.now();
    return now.timeZoneOffset.inHours;
  }

  /// Returns the timezone offset formatted as a string.
  ///
  /// Example: "GMT+1", "GMT-5", "GMT+0"
  static String getTimezoneOffsetString() {
    final offsetHours = getTimezoneOffsetHours();
    if (offsetHours >= 0) {
      return 'GMT+$offsetHours';
    } else {
      return 'GMT$offsetHours';
    }
  }

  /// Formats a DateTime with timezone information.
  ///
  /// Example: "2024-01-15 10:30:00 GMT+1"
  static String formatWithTimezone(
    DateTime dateTime, {
    bool convertToLocal = true,
  }) {
    final localDate = convertToLocal && dateTime.isUtc
        ? gmtToLocal(dateTime)
        : dateTime;

    final year = localDate.year.toString();
    final month = localDate.month.toString().padLeft(2, '0');
    final day = localDate.day.toString().padLeft(2, '0');
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');
    final second = localDate.second.toString().padLeft(2, '0');

    return '$year-$month-$day $hour:$minute:$second ${getTimezoneOffsetString()}';
  }

  /// Checks if the device timezone is GMT/UTC (offset = 0).
  static bool isGmtTimezone() {
    return getTimezoneOffsetHours() == 0;
  }

  /// Returns the full timezone offset including minutes.
  ///
  /// Example: Duration(hours: 1, minutes: 30) for GMT+1:30
  static Duration getTimezoneOffset() {
    return DateTime.now().timeZoneOffset;
  }
}
