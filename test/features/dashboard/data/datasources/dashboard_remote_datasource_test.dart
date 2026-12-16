import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/dashboard/data/datasources/dashboard_remote_datasource.dart';

import '../../../../fixtures/fixture_helper.dart';

class MockNetworkProvider extends Mock implements NetworkProvider {}

void main() {
  late MockNetworkProvider networkProvider;
  late DashboardRemoteDataSourceImpl dataSource;

  setUp(() {
    networkProvider = MockNetworkProvider();
    dataSource = DashboardRemoteDataSourceImpl(networkProvider);
  });

  void stubResponse(Map<String, dynamic> data) {
    when(
      () => networkProvider.call(
        path: Endpoints.getUser,
        method: RequestMethod.get,
      ),
    ).thenAnswer(
      (_) async => Response(data: data, requestOptions: RequestOptions()),
    );
  }

  test('returns the user', () async {
    stubResponse(FixtureHelper.loadJsonMap('user_response'));

    final user = await dataSource.getUser();
    expect(user.username, 'customer1');
    expect(user.balance, 100000.0);
  });

  test('throws when it was not a success', () async {
    stubResponse({'status': 'error'});

    await expectLater(dataSource.getUser(), throwsA(isA<ApiError>()));
  });
}
