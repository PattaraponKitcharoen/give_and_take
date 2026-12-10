import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/screens/terms_acceptance_screen.dart';

void main() {
  Future<Future<bool>> open(WidgetTester tester) async {
    late Future<bool> result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => result = TermsAcceptanceScreen.show(context),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  bool acceptEnabled(WidgetTester tester) {
    final button = find.descendant(
        of: find.byKey(const Key('terms-accept')),
        matching: find.byWidgetPredicate((w) => w is GestureDetector || w is InkWell));
    final ink = tester.widgetList(button).whereType<InkWell>();
    return ink.isNotEmpty && ink.first.onTap != null;
  }

  testWidgets('accept unlocks only after reading to the end', (tester) async {
    final result = await open(tester);
    expect(acceptEnabled(tester), isFalse);
    await tester.drag(find.byKey(const Key('terms-scroll')), const Offset(0, -100000));
    await tester.pumpAndSettle();
    expect(acceptEnabled(tester), isTrue);
    await tester.tap(find.byKey(const Key('terms-accept')));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('decline returns false', (tester) async {
    final result = await open(tester);
    await tester.tap(find.byKey(const Key('terms-decline')));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });
}
