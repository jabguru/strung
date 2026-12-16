import 'package:dart_mappable/dart_mappable.dart';

final class DefaultValueHook<T> extends MappingHook {
  const DefaultValueHook(this.defaultValue);

  final T defaultValue;

  @override
  Object? beforeEncode(Object? value) {
    if (value == null) {
      return defaultValue;
    }
    return value;
  }

  @override
  Object? beforeDecode(Object? value) {
    if (value == null) {
      return defaultValue;
    }
    return value;
  }
}
