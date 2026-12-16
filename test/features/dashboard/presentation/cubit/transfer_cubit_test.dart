import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/models/transaction.dart';
import 'package:strung/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:strung/features/dashboard/presentation/cubit/transfer_cubit.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  const transaction = TransactionModel(id: '1', reference: 'REF', amount: 10.0);
  late MockDashboardRepository repository;

  Future<Either<Failure, TransactionModel>> request() => repository.transfer(
    recipientId: 'ada',
    amount: 10.0,
    pin: '0123',
    description: 'Lunch',
  );

  Future<void> send(TransferCubit cubit) => cubit.transfer(
    recipientId: 'ada',
    amount: 10.0,
    pin: '0123',
    description: 'Lunch',
  );

  setUp(() => repository = MockDashboardRepository());

  blocTest(
    'a second tap does not send twice',
    setUp: () =>
        when(request).thenAnswer((_) async => const Right(transaction)),
    build: () => TransferCubit(repository: repository),
    act: (cubit) async {
      await Future.wait([send(cubit), send(cubit)]);
      await send(cubit);
    },
    expect: () => [
      TransferLoading(),
      const TransferSuccess(transaction: transaction),
    ],
    verify: (_) => verify(request).called(1),
  );

  final failures = <Failure, TransferState>{
    const Failure(message: 'Wrong PIN'): const TransferError(
      message: 'Wrong PIN',
      title: null,
    ),
    const UnconfirmedTransferFailure(): const TransferError(
      message: 'Check your balance before trying again.',
      title: "We couldn't confirm this transfer",
      isUnconfirmed: true,
    ),
    const SessionExpiredFailure(): TransferInitial(),
  };
  failures.forEach((failure, state) {
    blocTest(
      'handles a ${failure.runtimeType}',
      setUp: () => when(request).thenAnswer((_) async => Left(failure)),
      build: () => TransferCubit(repository: repository),
      act: send,
      expect: () => [TransferLoading(), state],
    );
  });
}
