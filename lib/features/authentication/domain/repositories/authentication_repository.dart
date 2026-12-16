import 'package:fpdart/fpdart.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';

abstract class AuthenticationRepository {
  Future<Either<Failure, LoginResponseModel>> login({
    required String email,
    required String password,
  });
}
