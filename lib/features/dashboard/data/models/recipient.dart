import 'package:dart_mappable/dart_mappable.dart';

part 'recipient.mapper.dart';

/// A Strung user money can be sent to.
@MappableClass()
class RecipientModel with RecipientModelMappable {
  final String id;
  final String firstName;
  final String? lastName;

  /// Without the @.
  final String username;

  /// The address of their picture, if they have one.
  final String? photo;

  const RecipientModel({
    required this.id,
    required this.firstName,
    required this.username,
    this.lastName,
    this.photo,
  });

  String get name => [firstName, ?lastName].join(' ').trim();

  factory RecipientModel.fromMap(Map<String, dynamic> map) =>
      RecipientModelMapper.fromMap(map);
}
