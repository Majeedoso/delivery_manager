import 'package:dartz/dartz.dart' show Right;
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/messages/domain/entities/message.dart';
import 'package:delivery_manager/features/messages/presentation/controller/conversation_bloc.dart';
import 'package:delivery_manager/features/messages/presentation/screens/conversation_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// One person's conversation, shared by every manager: they read Hanya, never
/// which manager wrote.
void main() {
  late List<Message> messages;

  setUp(
    () => messages = [
      Message(
        id: 2,
        body: 'Take the afternoon',
        mine: true,
        createdAt: DateTime(2027, 1, 1, 14, 5),
      ),
      Message(
        id: 1,
        body: "I can't work tomorrow",
        mine: false,
        createdAt: DateTime(2027, 1, 1, 14),
      ),
    ],
  );

  Future<void> open(
    WidgetTester tester, {
    String name = 'Karim B.',
    ThemeMode themeMode = ThemeMode.light,
    Locale locale = const Locale('en'),
  }) => pumpPage(
    tester,
    BlocProvider(
      create: (_) => ConversationBloc(
        getMessages: (_) async =>
            Right(MessagesPage(messages: messages, hasMore: false)),
        sendMessage: (_) async => Right(messages.first),
      ),
      child: ConversationScreen(
        person: (id: 12, name: name, app: ManagedApp.driver),
      ),
    ),
    themeMode: themeMode,
    locale: locale,
  );

  testWidgets('says who they are, and signs Hanya', (tester) async {
    await open(tester);

    expect(find.text('Driver · Karim B.'), findsOneWidget);
    expect(find.textContaining('Karim B. · '), findsOneWidget);
    expect(find.textContaining('Hanya · '), findsOneWidget);
    expect(find.textContaining('Service news only, no offers'), findsOneWidget);
  });

  testWidgets('their answer shows as its alert comes', (tester) async {
    await open(tester);
    messages = [
      Message(
        id: 3,
        body: 'Thank you',
        mine: false,
        createdAt: DateTime(2027, 1, 1, 14, 6),
      ),
      ...messages,
    ];

    NotificationService.announcePaymentMessage();
    await tester.pumpAndSettle();

    expect(find.text('Thank you'), findsOneWidget);
  });

  for (final themeMode in const [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('its messages can be read in ${themeMode.name} mode', (
      tester,
    ) async {
      await open(tester, themeMode: themeMode);

      for (final text in const ['Take the afternoon', "I can't work tomorrow"]) {
        final colour = tester.widget<Text>(find.text(text)).style!.color!;
        final bubble =
            tester
                    .widget<Container>(
                      find
                          .ancestor(
                            of: find.text(text),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        expect(contrastOf(colour, bubble.color!), greaterThan(4.5));
      }
    });
  }

  for (final language in const ['fr', 'ar']) {
    testWidgets('fits a phone in $language, with a long name', (tester) async {
      await open(
        tester,
        name: 'Superette Nour et Frères de Ténès',
        locale: Locale(language),
      );

      expect(tester.takeException(), isNull);
      // No word of the app is cut, the reminder above all
      final words = AppLocalizations.of(
        tester.element(find.byType(ConversationScreen)),
      )!.messageNewsOnly;
      expect(
        tester.renderObject<RenderParagraph>(find.text(words)).didExceedMaxLines,
        isFalse,
      );
    });
  }
}
