import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

/// The number of payments waiting is read again whenever it may have changed
/// out of sight: back on top, whoever opened the page that closed, or the app
/// back from the background, and on a payment's message while it is on top.
void main() {
  late int back;
  late int announced;

  setUp(() {
    back = 0;
    announced = 0;
  });

  Future<void> pump(WidgetTester tester) => pumpPage(
    tester,
    _Page(onBack: () => back++, onAnnounced: () => announced++),
  );

  Future<void> close(WidgetTester tester) async {
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
  }

  testWidgets('back on top after a page a notification opened', (
    tester,
  ) async {
    await pump(tester);
    expect(back, 0, reason: 'its first read is its own');

    // As a notification does: straight on the navigator, not from the page
    navigatorKey.currentState!.pushNamed('/bank-archive');
    await tester.pumpAndSettle();
    expect(back, 0);
    await close(tester);

    expect(back, 1);
  });

  testWidgets('a dialog closing over it reads nothing', (tester) async {
    await pump(tester);

    showDialog<void>(
      context: navigatorKey.currentContext!,
      builder: (_) => const AlertDialog(content: Text('a question')),
    );
    await tester.pumpAndSettle();
    await close(tester);

    expect(back, 0);
  });

  testWidgets('a payment message reads it while it is on top only', (
    tester,
  ) async {
    await pump(tester);

    NotificationService.announcePaymentMessage();
    await tester.pump();
    expect(announced, 1);

    navigatorKey.currentState!.pushNamed('/bank-archive');
    await tester.pumpAndSettle();
    NotificationService.announcePaymentMessage();
    await tester.pump();
    expect(announced, 1, reason: 'under another page: read when back on top');

    await close(tester);
    expect(back, 1);
  });

  testWidgets('back from the background, it reads again', (tester) async {
    await pump(tester);

    leaveAndComeBack(tester);
    await tester.pump();

    expect(back, 1, reason: 'no message reached it while away');
  });

  testWidgets('not after a mere loss of focus (the shade pulled down)', (
    tester,
  ) async {
    await pump(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(back, 0, reason: 'its messages still reached it');
  });

  testWidgets('under another page, it waits to be back on top', (tester) async {
    await pump(tester);
    navigatorKey.currentState!.pushNamed('/bank-archive');
    await tester.pumpAndSettle();

    leaveAndComeBack(tester);
    await tester.pump();
    expect(back, 0);

    await close(tester);
    expect(back, 1);
  });

  testWidgets('gone, it hears nothing more', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());

    NotificationService.announcePaymentMessage();
    leaveAndComeBack(tester);
    await tester.pump();

    expect((back, announced), (0, 0));
  });
}

class _Page extends StatefulWidget {
  const _Page({required this.onBack, required this.onAnnounced});

  final VoidCallback onBack;
  final VoidCallback onAnnounced;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> with ReadAgain<_Page> {
  @override
  void whenBack() => widget.onBack();

  @override
  void whenAnnounced() => widget.onAnnounced();

  @override
  Widget build(BuildContext context) => const Text('bank');
}
