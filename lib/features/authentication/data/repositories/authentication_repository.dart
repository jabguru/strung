import 'package:fpdart/fpdart.dart';
import 'package:strung/core/data/repositories/base_repository.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';

class AuthenticationRepositoryImpl extends BaseRepository
    implements AuthenticationRepository {
  final AuthenticationRemoteDataSource _remoteDataSource;
  AuthenticationRepositoryImpl({required this._remoteDataSource});

  @override
  Future<Either<Failure, LoginResponseModel>> login({
    required String email,
    required String password,
  }) async {
    return handleRequest(
      () => _remoteDataSource.login(email: email, password: password),
      // ApiError reports every 401 as an expired session, but while logging in
      // it means the credentials are wrong.
      onError: (e) => Left(
        e.errorCode == 'SESSION_TIMEOUT'
            ? const Failure(
                title: 'Login failed',
                message: 'Incorrect email or password.',
              )
            : Failure(title: e.errorTitle, message: e.errorMessage),
      ),
    );
  }
}
