import 'package:strung/global/util/timezone_converter.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:intl/intl.dart';

/// Hook to convert String date to DateTime object during deserialization
/// and DateTime to String during serialization.
///
/// Usage in @MappableClass:
/// ```dart
/// @MappableClass()
/// class MyModel with MyModelMappable {
///   @MappableField(hook: DateTimeHook())
///   final DateTime? createdAt;
///
///   // With automatic timezone conversion from GMT to local
///   @MappableField(hook: DateTimeHook(convertFromGmt: true))
///   final DateTime? timestamp;
/// }
/// ```
class DateTimeHook extends MappingHook {
  /// Whether to convert GMT/UTC to local timezone during deserialization
  final bool convertFromGmt;

  const DateTimeHook({this.convertFromGmt = true});

  @override
  Object? beforeDecode(Object? value) {
    if (value == null) return null;
    if (value is DateTime) {
      return convertFromGmt ? TimezoneConverter.gmtToLocal(value) : value;
    }
    if (value is String) {
      try {
        final dateTime = DateTime.parse(value);
        return convertFromGmt
            ? TimezoneConverter.gmtToLocal(dateTime)
            : dateTime;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Object? beforeEncode(Object? value) {
    if (value == null) return null;
    if (value is DateTime) {
      return value.toIso8601String();
    }
    return value;
  }
}

/// Hook to convert String date to DateTime object during deserialization
/// and DateTime to date-only String (yyyy-MM-dd) during serialization.
///
/// Usage in @MappableClass:
/// ```dart
/// @MappableClass()
/// class MyModel with MyModelMappable {
///   @MappableField(hook: DateHook())
///   final DateTime? startDate;
///
///   // With automatic timezone conversion from GMT to local
///   @MappableField(hook: DateHook(convertFromGmt: true))
///   final DateTime? eventDate;
/// }
/// ```
class DateHook extends MappingHook {
  /// Whether to convert GMT/UTC to local timezone during deserialization
  final bool convertFromGmt;

  const DateHook({this.convertFromGmt = false});

  static final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  Object? beforeDecode(Object? value) {
    if (value == null) return null;
    if (value is DateTime) {
      return convertFromGmt ? TimezoneConverter.gmtToLocal(value) : value;
    }
    if (value is String) {
      try {
        final dateTime = DateTime.parse(value);
        return convertFromGmt
            ? TimezoneConverter.gmtToLocal(dateTime)
            : dateTime;
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Object? beforeEncode(Object? value) {
    if (value == null) return null;
    if (value is DateTime) {
      return _dateFormat.format(value);
    }
    return value;
  }
}

/// Hook to convert String time (HH:mm:ss) to Duration during deserialization
/// and Duration back to String (HH:mm:ss) during serialization.
///
/// The Duration represents the time elapsed since midnight (00:00:00).
///
/// Usage in @MappableClass:
/// ```dart
/// @MappableClass()
/// class MyModel with MyModelMappable {
///   @MappableField(hook: TimeHook())
///   final Duration? openingTime;
/// }
/// ```
class TimeHook extends MappingHook {
  const TimeHook();

  @override
  Object? beforeDecode(Object? value) {
    if (value == null) return null;
    if (value is Duration) return value;
    if (value is String) {
      try {
        final parts = value.split(':');
        if (parts.length != 3) return null;

        final hours = int.parse(parts[0]);
        final minutes = int.parse(parts[1]);
        final seconds = int.parse(parts[2]);

        return Duration(hours: hours, minutes: minutes, seconds: seconds);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Object? beforeEncode(Object? value) {
    if (value == null) return null;
    if (value is Duration) {
      final hours = value.inHours.toString().padLeft(2, '0');
      final minutes = (value.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
      return '$hours:$minutes:$seconds';
    }
    return value;
  }
}
