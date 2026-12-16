import 'package:flutter_test/flutter_test.dart';
import 'package:strung/features/authentication/data/models/user.dart';

import '../../../../fixtures/fixture_helper.dart';

void main() {
  Map<String, dynamic> json() => {
    ...FixtureHelper.loadJsonMap('user_response')['user']
        as Map<String, dynamic>,
  };

  test('reads what the API sends', () {
    final user = UserModel.fromMap(json());
    expect(user.firstName, 'Cara');
    expect(user.lastName, 'Customer');
    expect(user.username, 'customer1');
    expect(user.accountNumber, '2811107942');
    expect(user.balance, 100000.0);
  });

  test('reads the balance from kobo, as text or a number', () {
    expect(UserModel.fromMap(json()..['balance'] = '0.00').balance, 0.0);
    expect(UserModel.fromMap(json()..['balance'] = 150025).balance, 1500.25);
  });

  test('works without an account number', () {
    expect(
      UserModel.fromMap(json()..remove('accountNumber')).accountNumber,
      isNull,
    );
  });
}
