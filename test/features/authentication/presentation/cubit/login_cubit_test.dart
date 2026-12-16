import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/login_response.dart';
import 'package:strung/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:strung/features/authentication/presentation/cubit/login_cubit.dart';

import '../../../../fixtures/fixture_helper.dart';

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

void main() {
  late MockAuthenticationRepository repository;

  setUp(() {
    repository = MockAuthenticationRepository();
  });

  final response = LoginResponseModel.fromMap(
    FixtureHelper.loadJsonMap('login_response'),
  );

  Future<Either<Failure, LoginResponseModel>> request() =>
      repository.login(email: 'ada@example.com', password: 'secret');

  blocTest<LoginCubit, LoginState>(
    'emits [Loading, Success] when login() succeeds',
    build: () {
      when(request).thenAnswer((_) async => Right(response));
      return LoginCubit(repository: repository);
    },
    act: (cubit) => cubit.login(email: 'ada@example.com', password: 'secret'),
    expect: () => [LoginLoading(), LoginSuccess(user: response.user)],
    verify: (_) => verify(request).called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [Loading, Error] when login() fails',
    build: () {
      when(request).thenAnswer(
        (_) async => const Left(Failure(message: 'boom', title: 'Error')),
      );
      return LoginCubit(repository: repository);
    },
    act: (cubit) => cubit.login(email: 'ada@example.com', password: 'secret'),
    expect: () => [
      LoginLoading(),
      const LoginError(message: 'boom', title: 'Error'),
    ],
  );
}
