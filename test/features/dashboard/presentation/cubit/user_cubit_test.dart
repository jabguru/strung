import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/user_cubit.dart';

import '../../../../sample_user.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;
  final old = sampleUser(balance: 10.0);
  final latest = sampleUser(balance: 20.0);
  const failure = Failure(message: 'boom', title: 'Error');

  setUp(() => repository = MockDashboardRepository());

  UserCubit build(Either<Failure, UserModel> response) {
    when(repository.getUser).thenAnswer((_) async => response);
    return UserCubit(repository: repository);
  }

  blocTest<UserCubit, UserState>(
    'getUser() emits [Loading, Success]',
    build: () => build(Right(latest)),
    act: (cubit) => cubit.getUser(),
    expect: () => [const UserLoading(), UserSuccess(user: latest)],
  );

  blocTest<UserCubit, UserState>(
    'getUser() keeps the last known user when it fails',
    build: () => build(const Left(failure)),
    seed: () => UserSuccess(user: old),
    act: (cubit) => cubit.getUser(),
    expect: () => [
      UserLoading(user: old),
      UserError(message: 'boom', title: 'Error', user: old),
    ],
  );

  blocTest<UserCubit, UserState>(
    'refreshQuietly() goes straight to the new user',
    build: () => build(Right(latest)),
    seed: () => UserSuccess(user: old),
    act: (cubit) => cubit.refreshQuietly(),
    expect: () => [UserSuccess(user: latest)],
  );

  blocTest<UserCubit, UserState>(
    'refreshQuietly() changes nothing when it fails',
    build: () => build(const Left(failure)),
    seed: () => UserSuccess(user: old),
    act: (cubit) => cubit.refreshQuietly(),
    expect: () => <UserState>[],
  );

  blocTest<UserCubit, UserState>(
    'refreshQuietly() shows loading when there is no user yet',
    build: () => build(Right(latest)),
    act: (cubit) => cubit.refreshQuietly(),
    expect: () => [const UserLoading(), UserSuccess(user: latest)],
  );

  test('a response that arrives after reset() is ignored', () async {
    final response = Completer<Either<Failure, UserModel>>();
    when(repository.getUser).thenAnswer((_) => response.future);
    final cubit = UserCubit(repository: repository);
    addTearDown(cubit.close);

    final request = cubit.getUser();
    cubit.reset();
    response.complete(Right(latest));
    await request;
    expect(cubit.state, UserInitial());
  });
}
