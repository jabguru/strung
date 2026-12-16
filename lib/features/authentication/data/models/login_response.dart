import 'package:dart_mappable/dart_mappable.dart';
import 'package:strung/features/authentication/data/models/user.dart';

part 'login_response.mapper.dart';

@MappableClass()
class LoginResponseModel with LoginResponseModelMappable {
  final String token;

  /// Not used yet, as there is no endpoint to refresh the token with.
  final String? refreshToken;
  final UserModel user;

  const LoginResponseModel({
    required this.token,
    required this.user,
    this.refreshToken,
  });

  factory LoginResponseModel.fromJson(String json) =>
      LoginResponseModelMapper.fromJson(json);
  factory LoginResponseModel.fromMap(Map<String, dynamic> map) =>
      LoginResponseModelMapper.fromMap(map);
}
