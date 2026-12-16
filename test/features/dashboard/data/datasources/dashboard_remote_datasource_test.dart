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

  group('getRecipients', () {
    setUp(
      () =>
          when(
            () => networkProvider.call(
              path: Endpoints.users,
              method: RequestMethod.get,
              queryParams: any(named: 'queryParams'),
            ),
          ).thenAnswer(
            (_) async => Response(
              data: FixtureHelper.loadJsonMap('users_response'),
              requestOptions: RequestOptions(),
            ),
          ),
    );

    Map<String, dynamic> sentQuery() =>
        verify(
              () => networkProvider.call(
                path: Endpoints.users,
                method: RequestMethod.get,
                queryParams: captureAny(named: 'queryParams'),
              ),
            ).captured.single
            as Map<String, dynamic>;

    test('asks for the newest active customers', () async {
      final people = await dataSource.getRecipients();
      expect(people, hasLength(3));
      expect(people.first.name, 'Halima Ogunleye');
      expect(people.first.photo, endsWith('women/63.jpg'));
      expect(people[1].photo, isNull);
      expect(sentQuery(), {
        'type': 'customer',
        'isActive': true,
        'page': 1,
        'limit': 20,
        'sort': 'desc-createdAt',
        'fields': 'id,firstName,lastName,username,photo',
      });
    });

    test('searches the username and both names', () async {
      await dataSource.getRecipients(search: '@Halima');
      expect(
        sentQuery()['search'],
        'username,halima-firstName,halima-lastName,halima',
      );
    });

    // The API separates the parts of a search with commas and dashes.
    for (final text in ['Halima Lawal', 'halima-lawal', 'halima, LAWAL']) {
      test('finds "$text" by full name', () async {
        final people = await dataSource.getRecipients(search: text);
        expect([for (final person in people) person.name], ['Halima Lawal']);
        expect(
          sentQuery()['search'],
          'username,halima-firstName,halima-lastName,halima',
        );
      });
    }
  });

  group('transfer', () {
    void stubTransfer(Map<String, dynamic> data) =>
        when(
          () => networkProvider.call(
            path: Endpoints.transfer,
            method: RequestMethod.post,
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => Response(data: data, requestOptions: RequestOptions()),
        );

    Future<Object?> send({String description = ''}) => dataSource.transfer(
      recipientId: 'ada',
      amount: 1500.50,
      pin: '0123',
      description: description,
    );

    Object? sentBody() => verify(
      () => networkProvider.call(
        path: Endpoints.transfer,
        method: RequestMethod.post,
        body: captureAny(named: 'body'),
      ),
    ).captured.single;

    test('sends naira and reads kobo', () async {
      stubTransfer(FixtureHelper.loadJsonMap('transfer_response'));
      final transaction = await dataSource.transfer(
        recipientId: 'ada',
        amount: 1500.50,
        pin: '0123',
        description: 'Lunch',
      );
      expect(transaction.reference, 'STR-8F4D2A91');
      expect(transaction.amount, 1500.50);
      expect(transaction.fee, 10.0);
      expect(transaction.total, 1510.50);
      expect(sentBody(), {
        'recipientId': 'ada',
        'amount': 1500.50,
        'description': 'Lunch',
        'transactionPin': '0123',
      });
    });

    test('leaves out an empty description', () async {
      stubTransfer(FixtureHelper.loadJsonMap('transfer_response'));
      await send();
      expect((sentBody()! as Map).containsKey('description'), isFalse);
    });

    test('an answer it cannot read may still have sent the money', () async {
      stubTransfer({
        'status': 'success',
        'transaction': <String, dynamic>{'id': 1},
      });
      await expectLater(
        send(),
        throwsA(
          isA<ApiError>().having((e) => e.mayHaveSucceeded, 'may have', isTrue),
        ),
      );
    });
  });
}
