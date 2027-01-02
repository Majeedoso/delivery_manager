import 'dart:async';

import 'package:clock/clock.dart';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/widgets/conversation_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump.dart';

/// The server's side of one conversation, its pages of ten from the newest.
class _Server {
  _Server(int count) {
    for (var i = 1; i <= count; i++) {
      receive('Message $i', mine: i.isOdd, at: DateTime(2027, 1, 1, 10, i));
    }
  }

  final messages = <Message>[];
  final asked = <int>[];
  Failure? refusal;

  void receive(String body, {bool mine = false, DateTime? at}) =>
      messages.insert(
        0,
        Message(
          id: messages.length + 1,
          body: body,
          mine: mine,
          createdAt: at ?? DateTime(2027, 1, 1, 14, 5),
        ),
      );

  Future<Either<Failure, MessagesPage>> page(int page) async {
    asked.add(page);
    if (refusal case final refusal?) return Left(refusal);
    return Right(
      MessagesPage(
        messages: messages.skip((page - 1) * 10).take(10).toList(),
        hasMore: messages.length > page * 10,
      ),
    );
  }

  Future<Either<Failure, Message>> send(String text) async {
    if (refusal case final refusal?) return Left(refusal);
    receive(text, mine: true);
    return Right(messages.first);
  }
}

/// A conversation's page, the same file in the six apps.
void main() {
  final now = DateTime(2027, 1, 1, 15);
  const again = Duration(seconds: 15);

  Widget view(_Server server, {String? note}) => Scaffold(
    body: BlocProvider(
      create: (_) => ConversationBloc(
        getMessages: server.page,
        sendMessage: server.send,
      ),
      child: ConversationView(
        me: 'You',
        other: 'Hanya',
        empty: 'Write to us.',
        note: note,
      ),
    ),
  );

  final field = find.byType(TextField);
  final send = find.byTooltip('Send');
  bool canSend(WidgetTester tester) =>
      tester
          .widget<IconButton>(
            find.ancestor(of: find.byIcon(Icons.send), matching: find.byType(IconButton)),
          )
          .onPressed !=
      null;
  String typed(WidgetTester tester) =>
      tester.widget<TextField>(field).controller!.text;

  test('a message says its day when it is not today\'s', () {
    withClock(Clock.fixed(DateTime(2027, 2, 3, 15)), () {
      expect(messageTime(DateTime(2027, 2, 3, 9, 5)), '09:05');
      expect(messageTime(DateTime(2027, 1, 31, 23, 59)), '31/01 23:59');
      expect(messageTime(DateTime(2026, 2, 3, 15)), '03/02/2026 15:00');
    });
  });

  testWidgets('each message says who wrote it and when, the newest at the '
      'bottom', (tester) async {
    final server = _Server(0)
      ..receive('We are closed on Friday', at: DateTime(2026, 12, 31, 18, 30))
      ..receive('I can work on Sunday', mine: true);
    await withClock(Clock.fixed(now), () => pumpPage(tester, view(server)));

    expect(find.text('Hanya · 31/12/2026 18:30'), findsOneWidget);
    expect(find.text('You · 14:05'), findsOneWidget);
    final theirs = tester.getRect(find.text('We are closed on Friday'));
    final mine = tester.getRect(find.text('I can work on Sunday'));
    expect(theirs.bottom, lessThan(mine.top));
    // Mine on the right, in English; theirs on the left
    expect(theirs.left, lessThan(40));
    expect(mine.right, greaterThan(phoneSize.width - 60));
  });

  testWidgets('a conversation with nothing in it says so', (tester) async {
    await pumpPage(tester, view(_Server(0), note: 'News only'));

    expect(find.text('Write to us.'), findsOneWidget);
    expect(find.text('News only'), findsOneWidget);
  });

  testWidgets('a message is sent without its spaces around, and the field is '
      'empty again', (tester) async {
    final server = _Server(1);
    await pumpPage(tester, view(server));
    expect(canSend(tester), isFalse);
    await tester.enterText(field, '   ');
    await tester.pump();
    expect(canSend(tester), isFalse);

    await tester.enterText(field, '  On my way ');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(server.messages.first.body, 'On my way');
    expect(find.text('On my way'), findsOneWidget);
    expect(typed(tester), isEmpty);
  });

  testWidgets('one refused says why, and its words stay', (tester) async {
    final server = _Server(1);
    await pumpPage(tester, view(server));
    server.refusal = const ServerFailure('This account is not active.');

    await tester.enterText(field, 'On my way');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(find.text('This account is not active.'), findsOneWidget);
    expect(typed(tester), 'On my way');
    expect(find.text('Message 1'), findsOneWidget);
    expect(canSend(tester), isTrue);
  });

  testWidgets('a message holds 300 letters at most', (tester) async {
    await pumpPage(tester, view(_Server(1)));

    await tester.enterText(field, 'a' * 320);

    expect(typed(tester), 'a' * 300);
  });

  testWidgets('the older ones come as it is scrolled up', (tester) async {
    final server = _Server(25);
    await pumpPage(tester, view(server));
    expect(find.text('Message 25'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Message 1'),
      find.byType(ListView),
      const Offset(0, 300),
    );

    expect(server.asked, [1, 2, 3]);
  });

  group('while it is open, it reads again every 15 seconds', () {
    testWidgets('and shows what came', (tester) async {
      final server = _Server(1);
      await pumpPage(tester, view(server));
      server.receive('Call me please');

      await tester.pump(again);
      await tester.pumpAndSettle();

      expect(find.text('Call me please'), findsOneWidget);
    });

    testWidgets('but not with the app away, and at once when it is back', (
      tester,
    ) async {
      final server = _Server(1);
      await pumpPage(tester, view(server));
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(again * 4);
      expect(server.asked, [1]);

      for (final state in const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(server.asked, [1, 1]);
      await tester.pump(again);
      expect(server.asked, [1, 1, 1]);
    });

    testWidgets('nor under another page', (tester) async {
      final server = _Server(1);
      await pumpPage(tester, view(server));
      final navigator = Navigator.of(tester.element(field));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pump(again * 4);
      expect(server.asked, [1]);
      navigator.pop();
      await tester.pumpAndSettle();
      await tester.pump(again);
      expect(server.asked, [1, 1]);
    });
  });

  testWidgets('one that cannot be read says why, with Retry', (tester) async {
    final server = _Server(1)
      ..refusal = const NetworkFailure('Network connection error');
    await pumpPage(tester, view(server));
    expect(find.text('Message 1'), findsNothing);
    expect(field, findsNothing);

    server.refusal = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Message 1'), findsOneWidget);
  });

  for (final language in const ['fr', 'ar']) {
    testWidgets('fits a phone in $language, with the longest message', (
      tester,
    ) async {
      final longest = 'Livraison ' * 30;
      final server = _Server(0)
        ..receive(longest, mine: true)
        ..receive('السائق لا يرد على الهاتف');
      await pumpPage(
        tester,
        view(server, note: 'News only'),
        locale: Locale(language),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(longest), findsOneWidget);
      // Arabic is read from the right, whatever the app's language
      final arabic = tester.widget<Text>(find.text('السائق لا يرد على الهاتف'));
      expect(arabic.textDirection, TextDirection.rtl);
      expect(
        tester.widget<Text>(find.text(longest)).textDirection,
        TextDirection.ltr,
      );
    });
  }
}
