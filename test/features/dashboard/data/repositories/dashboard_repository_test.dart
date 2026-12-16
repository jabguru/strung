import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/error/failures.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:strung/features/authentication/data/models/user.dart';
import 'package:strung/features/dashboard/data/repositories/dashboard_repository.dart';

import '../../../../sample_user.dart';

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
    final response = sampleUser(balance: 10.0);
    when(remoteDataSource.getUser).thenAnswer((_) async => response);

    expect(await repository.getUser(), Right<Failure, UserModel>(response));
  });

  test('turns an ApiError into a Failure', () async {
    when(remoteDataSource.getUser)
        .thenThrow(ApiError(errorMessage: 'boom', errorTitle: 'Error'));

    final failure = (await repository.getUser()).getLeft().toNullable();

    expect(failure?.message, 'boom');
    expect(failure?.title, 'Error');
  });
}
