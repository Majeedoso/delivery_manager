import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/to_send_sheet.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// What the server does not have yet, why, and what can be done about it.
void main() {
  final en = AppLocalizationsEn();
  const refused = RefusedCheck(
    uuid: 'a',
    label: 'Cola Amazone 1 L',
    barcode: '6134318001610',
    reason: 'This category is gone.',
  );
  const nameless = RefusedCheck(
    uuid: 'b',
    label: '',
    barcode: '6130012345678',
    reason: 'The photo is too large.',
  );

  late MockCatalogSyncBloc sync;
  late StreamController<CatalogSyncState> states;

  setUpAll(registerFallbacks);

  setUp(() {
    sync = MockCatalogSyncBloc();
    states = StreamController<CatalogSyncState>.broadcast();
    addTearDown(states.close);
  });

  Future<void> open(
    WidgetTester tester,
    CatalogSyncState state, {
    Locale locale = const Locale('en'),
  }) async {
    whenListen(sync, states.stream, initialState: state);
    await pumpOpener<void>(
      tester,
      (context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => BlocProvider<CatalogSyncBloc>.value(
          value: sync,
          child: const ToSendSheet(),
        ),
      ),
      locale: locale,
      settle: !state.isBusy,
    );
    if (state.isBusy) await tester.pump(const Duration(seconds: 1));
  }

  List<Object?> asked() => verify(() => sync.add(captureAny())).captured;

  testWidgets('says what waits and how old the catalog is, and sends at '
      'once', (tester) async {
    await open(
      tester,
      CatalogSyncState(
        lastSync: DateTime(2027, 1, 10, 9, 30),
        outbox: const Outbox(waiting: 12, inReview: 2),
      ),
    );
    expect(find.text(en.checksToSend(12)), findsOneWidget);
    expect(find.text(en.checksInReview(2)), findsOneWidget);
    expect(
      find.textContaining(en.catalogUpdatedOn('Jan 10, 2027')),
      findsOneWidget,
    );
    expect(find.text(en.refusedByServer), findsNothing);

    await tester.tap(find.text(en.sendNow));
    expect(asked(), [const SyncCatalogEvent(isAsked: true)]);

    states.add(const CatalogSyncState());
    await tester.pumpAndSettle();
    expect(find.text(en.checksToSend(0)), findsOneWidget);
    expect(find.text(en.checksInReview(0)), findsNothing);
  });

  testWidgets('while it sends, a second tap does nothing', (tester) async {
    await open(
      tester,
      const CatalogSyncState(
        isBusy: true,
        downloaded: 2000,
        outbox: Outbox(waiting: 3),
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text(en.productsReceived(2000)), findsOneWidget);
    await tester.tap(find.text(en.sendNow));
    verifyNever(() => sync.add(any()));
  });

  for (final (problem, message, says) in [
    (SyncProblem.offline, '', en.noInternetConnection),
    (SyncProblem.signedOut, 'Unauthenticated.', en.signInToSend(3)),
    (SyncProblem.notNow, '', en.serverNotNow),
    (SyncProblem.notNow, 'Too many requests.', 'Too many requests.'),
    (SyncProblem.refused, 'Insufficient permissions.',
        'Insufficient permissions.'),
    (SyncProblem.notKept, '', en.notKeptOnPhone),
  ]) {
    testWidgets('a try that stopped says why: $says', (tester) async {
      await open(
        tester,
        CatalogSyncState(
          outbox: const Outbox(waiting: 3),
          problem: problem,
          message: message,
        ),
      );
      expect(find.text(says), findsOneWidget);
      expect(
        find.text(problem == SyncProblem.signedOut ? en.login : en.sendNow),
        findsOneWidget,
      );
    });
  }

  testWidgets('a session that has ended is opened again from there', (
    tester,
  ) async {
    await open(
      tester,
      const CatalogSyncState(problem: SyncProblem.signedOut),
    );
    expect(find.text(en.signInToSend(0)), findsOneWidget);
    await tester.tap(find.text(en.login));
    await tester.pumpAndSettle();
    expect(find.text(routeText(AppRoutes.login)), findsOneWidget);
    expect(find.text('open', skipOffstage: false), findsNothing);
  });

  testWidgets('a refused check says why, and is tried again or given up after '
      'a question', (tester) async {
    await open(
      tester,
      const CatalogSyncState(outbox: Outbox(refused: [refused, nameless])),
    );
    for (final text in [
      en.refusedByServer,
      refused.label,
      refused.reason,
      // (by its barcode when nobody wrote its name)
      nameless.barcode!,
      nameless.reason,
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.tap(find.text(en.tryAgain));
    expect(asked(), [const RetryRefusedEvent()]);

    await tester.tap(find.byTooltip(en.delete).last);
    await tester.pumpAndSettle();
    expect(find.text(en.deleteCheckQuestion), findsOneWidget);
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    verifyNever(() => sync.add(any()));

    await tester.tap(find.byTooltip(en.delete).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, en.delete));
    await tester.pumpAndSettle();
    expect(asked(), [const ForgetCheckEvent('b')]);
  });

  for (final language in ['ar', 'fr', 'en']) {
    testWidgets('its words are whole in $language', (tester) async {
      await open(
        tester,
        CatalogSyncState(
          lastSync: DateTime(2027, 1, 10, 9, 30),
          outbox: const Outbox(
            waiting: 12,
            inReview: 2,
            refused: [refused, nameless],
          ),
          problem: SyncProblem.signedOut,
        ),
        locale: Locale(language),
      );
      expectWholeWords(tester);
      expectReadable(tester);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expectWholeWords(tester);
      expectReadable(tester);
    });
  }
}
