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
        path: Endpoints.getBalance,
        method: RequestMethod.get,
      ),
    ).thenAnswer(
      (_) async => Response(data: data, requestOptions: RequestOptions()),
    );
  }

  test('returns the balance', () async {
    stubResponse({
      'success': true,
      'data': FixtureHelper.loadJsonMap('balance_response'),
    });

    expect((await dataSource.getBalance()).balance, 2000000.50);
  });

  test('accepts a whole number', () async {
    stubResponse({
      'success': true,
      'data': {'balance': 500},
    });

    expect((await dataSource.getBalance()).balance, 500.0);
  });

  test('throws when success is false', () async {
    stubResponse({'success': false});

    await expectLater(dataSource.getBalance(), throwsA(isA<ApiError>()));
  });
}
