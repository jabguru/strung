import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/balance_cubit.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockDashboardRepository repository;

  setUp(() {
    repository = MockDashboardRepository();
  });

  blocTest<BalanceCubit, BalanceState>(
    'emits [Loading, Success] when getBalance() succeeds',
    build: () {
      when(repository.getBalance).thenAnswer(
        (_) async => const Right(BalanceResponseModel(balance: 10.0)),
      );
      return BalanceCubit(repository: repository);
    },
    act: (cubit) => cubit.getBalance(),
    expect: () => [BalanceLoading(), const BalanceSuccess(balance: 10.0)],
  );

  blocTest<BalanceCubit, BalanceState>(
    'emits [Loading, Error] when getBalance() fails',
    build: () {
      when(repository.getBalance).thenAnswer(
        (_) async => const Left(Failure(message: 'boom', title: 'Error')),
      );
      return BalanceCubit(repository: repository);
    },
    act: (cubit) => cubit.getBalance(),
    expect: () => [
      BalanceLoading(),
      const BalanceError(message: 'boom', title: 'Error'),
    ],
  );
}
