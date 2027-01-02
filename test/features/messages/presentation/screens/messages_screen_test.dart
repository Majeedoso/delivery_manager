import 'package:clock/clock.dart';
import 'package:dartz/dartz.dart' show Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/controller/messages_event.dart';
import 'package:delivery_manager/features/messages/presentation/screens/messages_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

class _MockGetConversations extends Mock implements GetConversationsUseCase {}

/// Home → Messages: a line for each person, with their answers not read, and
/// for each message to everyone.
void main() {
  late _MockGetConversations getConversations;
  final now = DateTime(2027, 1, 1, 15);

  const Person karim = (id: 12, name: 'Karim B.', app: ManagedApp.driver);
  final karimsAnswer = Conversation(
    person: karim,
    app: ManagedApp.driver,
    body: "I can't work tomorrow",
    mine: false,
    createdAt: DateTime(2027, 1, 1, 14, 5),
    unread: 2,
  );
  final toNour = Conversation(
    person: (id: 9, name: 'Superette Nour', app: ManagedApp.store),
    app: ManagedApp.store,
    body: 'Your photo is online',
    mine: true,
    createdAt: DateTime(2026, 12, 31, 18, 30),
  );
  final toAllDrivers = Conversation(
    app: ManagedApp.driver,
    body: 'We are closed on Friday',
    mine: true,
    createdAt: DateTime(2027, 1, 1, 13, 50),
  );
  final lines = [karimsAnswer, toAllDrivers, toNour];

  setUp(() => getConversations = _MockGetConversations());

  void serve(int page, List<Conversation> lines, {bool hasMore = false}) =>
      when(() => getConversations(page)).thenAnswer(
        (_) async => Right(
          ConversationsPage(conversations: lines, unread: 2, hasMore: hasMore),
        ),
      );

  Future<RouteLog> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    final routes = RouteLog();
    await withClock(
      Clock.fixed(now),
      () => pumpPage(
        tester,
        BlocProvider(
          create: (_) =>
              MessagesBloc(getConversations: getConversations)
                ..add(const LoadMessagesEvent()),
          child: const MessagesScreen(),
        ),
        locale: locale,
        themeMode: themeMode,
        routes: routes,
      ),
    );
    return routes;
  }

  testWidgets('says who wrote, their last words, when, and how many are not '
      'read', (tester) async {
    serve(1, lines);
    final semantics = tester.ensureSemantics();
    await open(tester);

    expect(find.text('Karim B. · Driver'), findsOneWidget);
    expect(find.text("I can't work tomorrow"), findsOneWidget);
    expect(find.text('14:05'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('2 unread messages')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('says when the last words are ours', (tester) async {
    serve(1, lines);
    await open(tester);

    expect(find.text('Superette Nour · Store'), findsOneWidget);
    expect(find.text('Hanya: Your photo is online'), findsOneWidget);
    expect(find.text('31/12/2026 18:30'), findsOneWidget);
  });

  testWidgets('each one\'s words read in their own direction', (
    tester,
  ) async {
    serve(1, [
      karimsAnswer,
      Conversation(
        person: (id: 3, name: 'نور', app: ManagedApp.customer),
        app: ManagedApp.customer,
        body: 'شكراً لكم!',
        mine: false,
        createdAt: now,
      ),
    ]);
    await open(tester, locale: const Locale('ar'));

    TextDirection? direction(String words) =>
        tester.widget<Text>(find.text(words)).textDirection;
    expect(direction("I can't work tomorrow"), TextDirection.ltr);
    expect(direction('شكراً لكم!'), TextDirection.rtl);
  });

  testWidgets('a message to everyone is whole there, and opens nothing', (
    tester,
  ) async {
    serve(1, lines);
    final routes = await open(tester);

    await tester.tap(find.text('All drivers'));
    await tester.pumpAndSettle();

    expect(find.text('We are closed on Friday'), findsOneWidget);
    expect(routes.names, ['/']);
  });

  testWidgets('a tap opens the conversation, and its answers are read on the '
      'way back', (tester) async {
    serve(1, lines);
    final routes = await open(tester);

    await tester.tap(find.text("I can't work tomorrow"));
    await tester.pumpAndSettle();
    expect(routes.last.name, AppRoutes.conversation);
    expect(routes.last.arguments, karim);

    serve(1, [toNour]);
    Navigator.of(
      tester.element(find.text(routeText(AppRoutes.conversation))),
    ).pop();
    await tester.pumpAndSettle();
    expect(find.text('2'), findsNothing);
  });

  testWidgets('an answer that comes while it is open shows at once', (
    tester,
  ) async {
    serve(1, [toAllDrivers]);
    await open(tester);
    serve(1, lines);

    NotificationService.announcePaymentMessage();
    await tester.pumpAndSettle();

    expect(find.text('Karim B. · Driver'), findsOneWidget);
  });

  testWidgets('opens a new message', (tester) async {
    serve(1, lines);
    final routes = await open(tester);

    await tester.tap(find.text('New message'));
    await tester.pumpAndSettle();

    expect(routes.last.name, AppRoutes.newMessage);
  });

  testWidgets('the next ones come as it is scrolled', (tester) async {
    Conversation line(int id) => Conversation(
      person: (id: id, name: 'Person $id', app: ManagedApp.customer),
      app: ManagedApp.customer,
      body: 'Hello',
      mine: false,
      createdAt: now,
    );
    serve(1, [for (var id = 1; id <= 10; id++) line(id)], hasMore: true);
    serve(2, [line(11)]);
    await open(tester);

    await scrollTo(tester, find.text('Person 11 · Customer'));

    verify(() => getConversations(2)).called(1);
  });

  testWidgets('none yet, it says so', (tester) async {
    serve(1, const []);
    await open(tester);

    expect(find.text('No messages yet'), findsOneWidget);
  });

  testWidgets('not read: says why, with Retry', (tester) async {
    when(() => getConversations(1)).thenAnswer(
      (_) async => const Left(NetworkFailure('Network connection error')),
    );
    await open(tester);

    serve(1, lines);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Karim B. · Driver'), findsOneWidget);
  });

  testWidgets('can be read in dark mode', (tester) async {
    serve(1, lines);
    await open(tester, themeMode: ThemeMode.dark);
    expectReadable(tester, minimum: 3);
  });

  for (final language in const ['fr', 'ar']) {
    testWidgets('fits a phone in $language', (tester) async {
      serve(1, [
        Conversation(
          person: (
            id: 3,
            name: 'Superette Nour et Frères de Ténès',
            app: ManagedApp.store,
          ),
          app: ManagedApp.store,
          body: 'Livraison ' * 30,
          mine: false,
          createdAt: DateTime(2026, 12, 31, 18, 30),
          unread: 120,
        ),
        ...lines,
      ]);
      await open(tester, locale: Locale(language));

      expect(tester.takeException(), isNull);
      expect(find.text('99+'), findsOneWidget);
      expectWholeWords(tester);
    });
  }
}
