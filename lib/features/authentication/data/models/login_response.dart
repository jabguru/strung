import 'package:dart_mappable/dart_mappable.dart';

part 'login_response.mapper.dart';

@MappableClass()
class LoginResponseModel with LoginResponseModelMappable {
  final String token;

  const LoginResponseModel({required this.token});

  factory LoginResponseModel.fromJson(String json) =>
      LoginResponseModelMapper.fromJson(json);
  factory LoginResponseModel.fromMap(Map<String, dynamic> map) =>
      LoginResponseModelMapper.fromMap(map);
}
