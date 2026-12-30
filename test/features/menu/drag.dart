import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Drags the first row of a list by its handle, under the second: in small
/// steps, as a finger goes, whatever the cards' height.
Future<void> dragFirstRowDown(WidgetTester tester) async {
  final drag = await tester.startGesture(
    tester.getCenter(find.byIcon(Icons.drag_handle).first),
  );
  await tester.pump();
  for (var i = 0; i < 12; i++) {
    await drag.moveBy(const Offset(0, 10));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  await drag.up();
  await tester.pumpAndSettle();
}
