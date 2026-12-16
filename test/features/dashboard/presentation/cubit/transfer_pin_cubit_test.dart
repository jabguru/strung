import 'package:flutter_test/flutter_test.dart';
import 'package:strung/features/dashboard/presentation/cubit/transfer_pin_cubit.dart';

void main() {
  test('takes four digits and can delete them', () {
    final cubit = TransferPinCubit();
    addTearDown(cubit.close);

    cubit.deleteLast();
    expect(cubit.state, '');

    [1, 2, 3].forEach(cubit.addDigit);
    expect(cubit.isComplete, isFalse);

    [4, 5].forEach(cubit.addDigit);
    expect(cubit.state, '1234');
    expect(cubit.isComplete, isTrue);

    cubit.deleteLast();
    expect(cubit.state, '123');
    expect(cubit.isComplete, isFalse);
  });
}
