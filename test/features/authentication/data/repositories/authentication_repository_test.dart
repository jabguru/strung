import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';
import 'package:strung/features/authentication/data/repositories/authentication_repository.dart';

import '../../../../fixtures/fixture_helper.dart';

class MockAuthenticationRemoteDataSource extends Mock
    implements AuthenticationRemoteDataSource {}

void main() {
  late MockAuthenticationRemoteDataSource remoteDataSource;
  late AuthenticationRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockAuthenticationRemoteDataSource();
    repository = AuthenticationRepositoryImpl(
      remoteDataSource: remoteDataSource,
    );
  });

  group('login', () {
    final response = LoginResponseModel.fromMap(
      FixtureHelper.loadJsonMap('login_response'),
    );

    Future<LoginResponseModel> request() =>
        remoteDataSource.login(email: 'ada@example.com', password: 'secret');

    Future<Either<Failure, LoginResponseModel>> login() =>
        repository.login(email: 'ada@example.com', password: 'secret');

    test('returns Right(LoginResponseModel) on success', () async {
      when(request).thenAnswer((_) async => response);

      expect(await login(), Right(response));
      verify(request).called(1);
    });

    test('passes other API errors through', () async {
      when(request).thenThrow(
        ApiError(errorTitle: 'Connection issue', errorMessage: 'Retry'),
      );

      expect(
        await login(),
        const Left(Failure(title: 'Connection issue', message: 'Retry')),
      );
    });

    test(
      'reports a 401 as wrong credentials, not an expired session',
      () async {
        when(request).thenThrow(
          ApiError(
            errorCode: 'SESSION_TIMEOUT',
            errorTitle: 'Session expired',
            errorMessage: 'Please log in again to continue.',
          ),
        );

        expect(
          await login(),
          const Left(
            Failure(
              title: 'Login failed',
              message: 'Incorrect email or password.',
            ),
          ),
        );
      },
    );
  });
}
