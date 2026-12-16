import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/features/dashboard/presentation/cubit/send_amount_cubit.dart';
import 'package:strung/features/dashboard/presentation/widgets/amount_display.dart';

void main() {
  late SendAmountCubit cubit;

  Future<void> pump(WidgetTester tester, {bool reduceMotion = false}) async {
    cubit = SendAmountCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Center(
            child: BlocBuilder<SendAmountCubit, SendAmountState>(
              bloc: cubit,
              builder: (_, state) => AmountDisplay(state: state),
            ),
          ),
        ),
      ),
    );
  }

  /// The characters on screen, from left to right.
  String shown(WidgetTester tester) =>
      [for (final text in tester.widgetList<Text>(find.byType(Text))) text.data]
          .join();

  testWidgets('settles on the right amount after fast typing', (tester) async {
    await pump(tester);

    // Faster than the animations, with deletes and retyping in between.
    final steps = <VoidCallback>[
      for (final digit in [1, 2, 3, 4, 5, 6, 7]) () => cubit.addDigit(digit),
      cubit.deleteLast,
      cubit.deleteLast,
      () => cubit.addDigit(6),
      cubit.deleteLast,
      () => cubit.addDigit(6),
      cubit.addPoint,
      () => cubit.addDigit(5),
    ];
    for (final step in steps) {
      step();
      await tester.pump(const Duration(milliseconds: 30));
      // Screen readers get the amount at once, and only once.
      expect(find.bySemanticsLabel(cubit.state.formatted), findsOneWidget);
    }
    await tester.pumpAndSettle();
    expect(shown(tester), '₦123,456.50');

    for (var i = 0; i < 8; i++) {
      cubit.deleteLast();
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.pumpAndSettle();
    expect(shown(tester), '₦0.00');
    expect(tester.takeException(), isNull);
  });

  testWidgets('its width eases as digits come and go', (tester) async {
    await pump(tester);
    [1, 2].forEach(cubit.addDigit);
    await tester.pumpAndSettle();
    double width() => tester.getSize(find.byType(AmountDisplay)).width;

    for (final change in [() => cubit.addDigit(3), cubit.deleteLast]) {
      final from = width();
      change();
      final widths = [from];
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        widths.add(width());
      }
      final total = (widths.last - from).abs();
      expect(total, greaterThan(10.0));
      for (var i = 1; i < widths.length; i++) {
        expect((widths[i] - widths[i - 1]).abs(), lessThan(total * 0.35));
      }
    }
  });

  testWidgets('changes at once with reduced motion', (tester) async {
    await pump(tester, reduceMotion: true);
    [1, 2, 3].forEach(cubit.addDigit);
    await tester.pump();
    final width = tester.getSize(find.byType(AmountDisplay)).width;
    await tester.pumpAndSettle();
    expect(shown(tester), '₦123.00');
    expect(tester.getSize(find.byType(AmountDisplay)).width, width);

    cubit.deleteLast();
    await tester.pump();
    await tester.pump();
    final shorter = tester.getSize(find.byType(AmountDisplay)).width;
    await tester.pumpAndSettle();
    expect(shown(tester), '₦12.00');
    expect(tester.getSize(find.byType(AmountDisplay)).width, shorter);
  });
}
