import 'package:dart_mappable/dart_mappable.dart';

/// Reads an amount the API stores in kobo as naira, and writes it back as
/// kobo. Accepts both `150050` and `"150050.00"`.
class KoboHook extends MappingHook {
  const KoboHook();

  @override
  Object? beforeDecode(Object? value) {
    final kobo = value is String ? num.tryParse(value) : value;
    return kobo is num ? kobo / 100 : value;
  }

  @override
  Object? beforeEncode(Object? value) =>
      value is num ? (value * 100).round() : value;
}
