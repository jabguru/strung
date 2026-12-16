import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/dashboard/data/models/balance_response.dart';
import 'package:strung/features/dashboard/data/repositories/dashboard_repository.dart';

class MockDashboardRemoteDataSource extends Mock
    implements DashboardRemoteDataSource {}

void main() {
  late MockDashboardRemoteDataSource remoteDataSource;
  late DashboardRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockDashboardRemoteDataSource();
    repository = DashboardRepositoryImpl(remoteDataSource: remoteDataSource);
  });

  test('returns the balance on success', () async {
    const response = BalanceResponseModel(balance: 10.0);
    when(remoteDataSource.getBalance).thenAnswer((_) async => response);

    expect(
      await repository.getBalance(),
      const Right<Failure, BalanceResponseModel>(response),
    );
  });

  test('turns an ApiError into a Failure', () async {
    when(remoteDataSource.getBalance)
        .thenThrow(ApiError(errorMessage: 'boom', errorTitle: 'Error'));

    final failure = (await repository.getBalance()).getLeft().toNullable();

    expect(failure?.message, 'boom');
    expect(failure?.title, 'Error');
  });
}
