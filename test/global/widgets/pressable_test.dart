import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/global/widgets/pressable.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    VoidCallback? onTap,
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Center(
        child: Pressable(
          onTap: onTap,
          child: const SizedBox.square(dimension: 100.0, key: Key('child')),
        ),
      ),
    ),
  );

  double width(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('child'))).width;

  testWidgets('shrinks while held, then returns and taps once', (tester) async {
    var taps = 0;
    await pump(tester, onTap: () => taps++);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 20));
    expect(width(tester), closeTo(97.0, 0.01));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(width(tester), 100.0);
    expect(taps, 1);
  });

  testWidgets('a quick tap can still be seen', (tester) async {
    await pump(tester, onTap: () {});
    await tester.tap(find.byType(Pressable));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(width(tester), lessThan(99.0));
    await tester.pumpAndSettle();
    expect(width(tester), 100.0);
  });

  testWidgets('stays still with reduced motion, or no onTap', (tester) async {
    for (final (onTap, reduceMotion) in [(() {}, true), (null, false)]) {
      await pump(tester, onTap: onTap, reduceMotion: reduceMotion);
      final gesture = await tester.startGesture(const Offset(400, 300));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(width(tester), 100.0);
      await gesture.up();
      await tester.pumpAndSettle();
    }
  });
}
