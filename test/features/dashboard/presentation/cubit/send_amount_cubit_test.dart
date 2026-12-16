import 'package:flutter_test/flutter_test.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';

void main() {
  late SendAmountCubit cubit;

  setUp(() => cubit = SendAmountCubit());
  tearDown(() => cubit.close());

  void type(String keys) {
    for (final key in keys.split('')) {
      switch (key) {
        case '.':
          cubit.addPoint();
        case '<':
          cubit.deleteLast();
        default:
          cubit.addDigit(int.parse(key));
      }
    }
  }

  final cases = <String, ({String shown, String pending, double amount})>{
    '': (shown: '0', pending: '.00', amount: 0.0),
    '10000': (shown: '10,000', pending: '.00', amount: 10000.0),
    // No leading zeros.
    '007': (shown: '7', pending: '.00', amount: 7.0),
    '.': (shown: '0.', pending: '00', amount: 0.0),
    '.5': (shown: '0.5', pending: '0', amount: 0.5),
    // One point and two decimals at most.
    '1500.2.59': (shown: '1,500.25', pending: '', amount: 1500.25),
    // Nine digits at most, but decimals can still follow.
    '1234567891': (shown: '123,456,789', pending: '.00', amount: 123456789.0),
    '123456789.5': (shown: '123,456,789.5', pending: '0', amount: 123456789.5),
    '12.3<<': (shown: '12', pending: '.00', amount: 12.0),
    '1<<<': (shown: '0', pending: '.00', amount: 0.0),
  };

  cases.forEach((keys, expected) {
    test('typing "$keys" shows ${expected.shown}', () {
      type(keys);

      final state = cubit.state;
      expect('${state.whole}${state.typedDecimals}', expected.shown);
      expect(state.untypedDecimals, expected.pending);
      expect(state.amount, expected.amount);
    });
  });

  test('reset clears the amount', () {
    type('42.5');
    cubit.reset();
    expect(cubit.state, const SendAmountState());
  });
}
