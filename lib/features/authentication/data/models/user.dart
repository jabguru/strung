import 'package:dart_mappable/dart_mappable.dart';
import 'package:strung/core/hooks/kobo_hook.dart';

part 'user.mapper.dart';

@MappableClass()
class UserModel with UserModelMappable {
  final String id;
  final String firstName;
  final String? lastName;
  final String username;
  final String email;
  final String? accountNumber;

  /// In naira.
  @MappableField(hook: KoboHook())
  final double balance;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.username,
    required this.email,
    required this.balance,
    this.lastName,
    this.accountNumber,
  });

  factory UserModel.fromJson(String json) => UserModelMapper.fromJson(json);
  factory UserModel.fromMap(Map<String, dynamic> map) =>
      UserModelMapper.fromMap(map);
}
