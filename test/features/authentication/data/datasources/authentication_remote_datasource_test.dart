import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';
import 'package:strung/features/authentication/data/datasources/authentication_remote_datasource.dart';

import '../../../../fixtures/fixture_helper.dart';

class MockNetworkProvider extends Mock implements NetworkProvider {}

void main() {
  late MockNetworkProvider networkProvider;
  late AuthenticationRemoteDataSourceImpl dataSource;

  setUp(() {
    networkProvider = MockNetworkProvider();
    dataSource = AuthenticationRemoteDataSourceImpl(networkProvider);
  });

  void stubResponse(Map<String, dynamic> data) {
    when(
      () => networkProvider.call(
        path: Endpoints.login,
        method: RequestMethod.post,
        body: {'email': 'ada@example.com', 'password': 'secret'},
      ),
    ).thenAnswer(
      (_) async => Response(data: data, requestOptions: RequestOptions()),
    );
  }

  test('posts the credentials and keeps the token', () async {
    stubResponse(FixtureHelper.loadJsonMap('login_response'));

    final result = await dataSource.login(
      email: 'ada@example.com',
      password: 'secret',
    );

    expect(result.token, 'test-token');
    expect(result.refreshToken, 'test-refresh-token');
    expect(result.user.balance, 100000.0);
    verify(() => networkProvider.updateToken('test-token')).called(1);
  });

  test('throws and keeps no token when it was not a success', () async {
    stubResponse({'status': 'error'});

    await expectLater(
      dataSource.login(email: 'ada@example.com', password: 'secret'),
      throwsA(isA<ApiError>()),
    );
    verifyNever(() => networkProvider.updateToken(any()));
  });
}
