import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/widgets/ui/empty_state.dart';

void main() {
  testWidgets('shows title, message and runs the action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'ยังไม่มีของที่ลงไว้',
          message: 'ลงของที่ไม่ได้ใช้แล้ว',
          actionLabel: 'ลงของชิ้นแรก',
          onAction: () => tapped = true,
        ),
      ),
    ));

    expect(find.text('ยังไม่มีของที่ลงไว้'), findsOneWidget);
    expect(find.text('ลงของที่ไม่ได้ใช้แล้ว'), findsOneWidget);
    await tester.tap(find.byKey(const Key('empty-state-action')));
    expect(tapped, isTrue);
  });

  testWidgets('no button without an action', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
          body: EmptyState(icon: Icons.search_off_rounded, title: 'ไม่พบ')),
    ));
    expect(find.byKey(const Key('empty-state-action')), findsNothing);
  });
}
