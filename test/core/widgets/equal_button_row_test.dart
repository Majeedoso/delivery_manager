import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

/// Buttons side by side: the same size (the owner's rule, 2026-11-21), and no
/// word of a label broken in two. At the theme's padding "Confirm" read
/// "Confir / m" in a dialog on a 360-wide phone (2026-12-24).
void main() {
  // The longest word on the apps' buttons ("Enable Notifications")
  const label = Text('Notifications');

  for (final phone in const [Size(360, 800), Size(411, 914)]) {
    for (final (kind, button) in <(String, Widget)>[
      ('an elevated', ElevatedButton(onPressed: () {}, child: label)),
      ('a filled', FilledButton(onPressed: () {}, child: label)),
      ('an outlined', OutlinedButton(onPressed: () {}, child: label)),
      ('a text', TextButton(onPressed: () {}, child: label)),
    ]) {
      testWidgets('$kind button of a dialog on a ${phone.width.toInt()}-wide '
          'phone: its word whole, the size of the one beside it', (
        tester,
      ) async {
        final other = TextButton(onPressed: () {}, child: const Text('OK'));
        await pumpPage(
          tester,
          AlertDialog(
            content: const Text('A question as wide as the dialog may be.'),
            actions: [
              EqualButtonRow(children: [button, other]),
            ],
          ),
        );
        tester.view.physicalSize = phone * 3;
        await tester.pumpAndSettle();

        final word = tester.renderObject<RenderParagraph>(
          find.text('Notifications'),
        );
        expect(
          word.getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(word.size.width),
        );
        expect(word.textAlign, TextAlign.center);
        expect(
          tester.getSize(find.byWidget(button)),
          tester.getSize(find.byWidget(other)),
        );
      });
    }
  }
}
