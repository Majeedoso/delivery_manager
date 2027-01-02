import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/screens/new_message_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/locator.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

class _MockSendToEveryone extends Mock implements SendToEveryoneUseCase {}

/// "New message": to one person, whose conversation opens, or to everyone of
/// one or several apps, asked first.
void main() {
  late _MockSendToEveryone sendToEveryone;
  late RouteLog routes;
  const Person karim = (id: 12, name: 'Karim B.', app: ManagedApp.driver);

  setUpAll(
    () => registerFallbackValue((apps: <ManagedApp>{}, text: '')),
  );

  setUp(() {
    sendToEveryone = _MockSendToEveryone();
    registerUseCase<SendToEveryoneUseCase>(sendToEveryone);
  });

  void answer(FutureOr<Either<Failure, void>> answer) =>
      when(() => sendToEveryone(any())).thenAnswer((_) async => answer);

  /// Opens the page over the messages, as the list does; the picker of a
  /// person gives Karim back.
  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    routes = RouteLog();
    usePhoneScreen(tester);
    await tester.pumpWidget(
      testApp(
        locale: locale,
        themeMode: themeMode,
        routes: routes,
        home: const Scaffold(body: Text('the messages')),
        onGenerateRoute: (settings) => switch (settings.name) {
          AppRoutes.newMessage => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const NewMessageScreen(),
          ),
          AppRoutes.personPicker => MaterialPageRoute<Person>(
            settings: settings,
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).pop(karim),
              child: const Text('Karim'),
            ),
          ),
          _ => stubRoute(settings),
        },
      ),
    );
    unawaited(
      Navigator.of(
        tester.element(find.text('the messages')),
      ).pushNamed(AppRoutes.newMessage),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('"One person" is a control of its own for a screen reader, not '
      'the whole card', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);

    final row = tester.getSemantics(find.text('One person'));
    expect(row.label, 'One person\nSearch by name or phone');
    expect(
      row.rect.height,
      tester.getSize(find.widgetWithText(ListTile, 'One person')).height,
    );
    semantics.dispose();
  });

  final send = find.widgetWithText(ElevatedButton, 'Send');
  bool canSend(WidgetTester tester) =>
      tester.widget<ElevatedButton>(send.first).enabled;

  Future<void> tapOn(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  testWidgets('goes to everyone of the apps ticked, once it is confirmed', (
    tester,
  ) async {
    answer(const Right(null));
    await open(tester);
    expect(canSend(tester), isFalse);

    await tapOn(tester, find.text('All drivers'));
    await tapOn(tester, find.text('All stores'));
    expect(canSend(tester), isFalse);
    await write(tester, '  We are closed on Friday ');
    await tapOn(tester, send);

    final question = find.byType(AlertDialog);
    Finder inQuestion(String text) =>
        find.descendant(of: question, matching: find.textContaining(text));
    expect(inQuestion('All drivers'), findsOneWidget);
    expect(inQuestion('All stores'), findsOneWidget);
    expect(inQuestion('All customers'), findsNothing);
    expect(inQuestion('It cannot be taken back.'), findsOneWidget);
    verifyNever(() => sendToEveryone(any()));

    await tester.tap(find.descendant(of: question, matching: send));
    await tester.pumpAndSettle();

    final sent =
        verify(() => sendToEveryone(captureAny())).captured.single
            as MessageToEveryone;
    expect(sent.apps, {ManagedApp.driver, ManagedApp.store});
    expect(sent.text, 'We are closed on Friday');
    expect(find.text('the messages'), findsOneWidget);
    expect(find.text('Message sent'), findsOneWidget);
  });

  testWidgets('cancelled at the question, nothing is sent', (tester) async {
    await open(tester);
    await tapOn(tester, find.text('All drivers'));
    await write(tester, 'We are closed on Friday');
    await tapOn(tester, send);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => sendToEveryone(any()));
    expect(find.text('We are closed on Friday'), findsOneWidget);
  });

  testWidgets('refused, it says why, and the words and the ticks stay', (
    tester,
  ) async {
    answer(const Left(NetworkFailure('Network connection error')));
    await open(tester);
    await tapOn(tester, find.text('All drivers'));
    await write(tester, 'We are closed on Friday');
    await tapOn(tester, send);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: send),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('We are closed on Friday'), findsOneWidget);
    expect(canSend(tester), isTrue);
  });

  testWidgets('goes once: nothing more is sent while it is on its way', (
    tester,
  ) async {
    final onItsWay = Completer<Either<Failure, void>>();
    answer(onItsWay.future);
    await open(tester);
    await tapOn(tester, find.text('All drivers'));
    await write(tester, 'We are closed on Friday');
    await tapOn(tester, send);
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: send),
    );
    // The question closes; the page waits, so nothing settles
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).enabled,
      isFalse,
    );
    onItsWay.complete(const Right(null));
    await tester.pumpAndSettle();
    expect(find.text('the messages'), findsOneWidget);
  });

  testWidgets('one person: chosen, their conversation takes its place', (
    tester,
  ) async {
    await open(tester);

    await tapOn(tester, find.text('One person'));
    await tester.tap(find.text('Karim'));
    await tester.pumpAndSettle();

    expect(routes.last.name, AppRoutes.conversation);
    expect(routes.last.arguments, karim);
    Navigator.of(
      tester.element(find.text(routeText(AppRoutes.conversation))),
    ).pop();
    await tester.pumpAndSettle();
    expect(find.text('the messages'), findsOneWidget);
  });

  testWidgets('nobody chosen, the page stays', (tester) async {
    await open(tester);

    await tapOn(tester, find.text('One person'));
    Navigator.of(tester.element(find.text('Karim'))).pop();
    await tester.pumpAndSettle();

    expect(find.text('One person'), findsOneWidget);
  });

  testWidgets('left with words typed, it asks first', (tester) async {
    await open(tester);
    await write(tester, 'We are closed on Friday');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leave without sending this message?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('We are closed on Friday'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('the messages'), findsOneWidget);
  });

  testWidgets('left with nothing typed, it closes', (tester) async {
    await open(tester);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('the messages'), findsOneWidget);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, themeMode: ThemeMode.dark);
    expectReadable(tester, minimum: 3);
  });

  for (final language in const ['fr', 'ar']) {
    testWidgets('fits a phone in $language', (tester) async {
      await open(tester, locale: Locale(language));

      expect(tester.takeException(), isNull);
      expectWholeWords(tester);
    });
  }
}
