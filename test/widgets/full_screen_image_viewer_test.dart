import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:give_and_take/widgets/full_screen_image_viewer.dart';

// 1x1 transparent PNG.
final _png = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

void main() {
  testWidgets('swipes between photos and returns the last index',
      (tester) async {
    late Future<int> result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => result = FullScreenImageViewer.show(
            context,
            images: List.generate(3, (_) => MemoryImage(_png)),
            initialIndex: 1,
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.fling(find.byKey(const Key('image-viewer-gallery')),
        const Offset(-400, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('3 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('image-viewer-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(await result, 2);
  });

  testWidgets('a single photo shows no counter', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: FullScreenImageViewer(images: [MemoryImage(_png)]),
    ));
    await tester.pump();
    expect(find.textContaining('/'), findsNothing);
  });
}
