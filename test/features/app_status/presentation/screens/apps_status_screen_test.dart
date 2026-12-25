import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_bloc.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_state.dart';
import 'package:delivery_manager/features/app_status/presentation/screens/apps_status_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

class _MockBloc extends MockBloc<AppsStatusEvent, AppsStatusState>
    implements AppsStatusBloc {}

class _AnyEvent extends Fake implements AppsStatusEvent {}

/// The apps' status (the owner's ask, 2026-12-25): each of the five apps
/// Online, Offline or Preview, all at once from the first row or each on its
/// own, and the note the Offline screen shows. One Save sends it all, asked
/// first when an app leaves Online while orders are in progress.
void main() {
  late _MockBloc bloc;
  late StreamController<AppsStatusState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  Map<ManagedApp, AppStatus> every(AppStatus status) => {
    for (final app in ManagedApp.values) app: status,
  };
  final online = every(AppStatus.online);
  AppsStatusState showing(AppsStatus page) =>
      AppsStatusState(status: AppsStatusLoad.loaded, appsStatus: page);
  final quiet = showing(AppsStatus(apps: online));
  final busy = showing(AppsStatus(apps: online, ordersInProgress: 3));

  setUpAll(() {
    registerFallbacks();
    registerFallbackValue(_AnyEvent());
  });

  setUp(() {
    bloc = _MockBloc();
    states = StreamController<AppsStatusState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    AppsStatusState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    final shown = state ?? quiet;
    whenListen(bloc, states.stream, initialState: shown);
    return pumpPage(
      tester,
      const AppsStatusScreen(),
      locale: locale,
      themeMode: themeMode,
      settle: shown.appsStatus != null,
      blocs: [BlocProvider<AppsStatusBloc>.value(value: bloc)],
    );
  }

  List<AppsStatusEvent> added() =>
      verify(() => bloc.add(captureAny())).captured.cast<AppsStatusEvent>();

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  /// [app]'s row (null: All apps), and its [label] segment.
  Finder segment(ManagedApp? app, String label) => find.descendant(
    of: find.byKey(ValueKey('appsStatus.${app?.name ?? 'all'}')),
    matching: find.text(label),
  );

  Set<AppStatus> selectedOn(WidgetTester tester, ManagedApp? app) => tester
      .widget<SegmentedButton<AppStatus>>(
        find.descendant(
          of: find.byKey(ValueKey('appsStatus.${app?.name ?? 'all'}')),
          matching: find.byType(SegmentedButton<AppStatus>),
        ),
      )
      .selected;

  /// Taps [finder] once the page is scrolled to it (a row below the screen is
  /// not built before).
  Future<void> tapShown(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(AppsStatusScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  ElevatedButton saveButton(WidgetTester tester) =>
      tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, en.save));

  testWidgets('each app says its status; nothing to save before a change', (
    tester,
  ) async {
    await pump(
      tester,
      state: showing(
        AppsStatus(
          apps: {...online, ManagedApp.customer: AppStatus.offline},
          note: 'Back at 14:00',
        ),
      ),
    );

    expect(selectedOn(tester, ManagedApp.customer), {AppStatus.offline});
    expect(selectedOn(tester, ManagedApp.driver), {AppStatus.online});
    // The five differ: All apps chooses none
    expect(selectedOn(tester, null), isEmpty);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Back at 14:00'), findsOneWidget);
    expect(find.text(en.ordersInProgressWarning(3)), findsNothing);
    expect(saveButton(tester).onPressed, isNull);
  });

  testWidgets('All apps sets the five at once, and Save sends them', (
    tester,
  ) async {
    await pump(tester);

    await tapShown(tester, segment(null, en.appStatusPreview));
    for (final app in ManagedApp.values) {
      expect(selectedOn(tester, app), {AppStatus.preview}, reason: app.name);
    }
    expect(selectedOn(tester, null), {AppStatus.preview});

    await tester.tap(find.widgetWithText(ElevatedButton, en.save));
    await tester.pumpAndSettle();

    // No order in progress: nothing to ask
    expect(find.byType(AlertDialog), findsNothing);
    expect(added(), [SaveAppsStatusEvent(apps: every(AppStatus.preview))]);
  });

  testWidgets('one app on its own, with a note: the others stay', (
    tester,
  ) async {
    await pump(tester);

    await tapShown(tester, segment(ManagedApp.restaurant, en.appStatusOffline));
    expect(selectedOn(tester, null), isEmpty);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Back at 14:00 ');
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, en.save));
    await tester.pumpAndSettle();

    expect(added(), [
      SaveAppsStatusEvent(
        apps: {...online, ManagedApp.restaurant: AppStatus.offline},
        note: 'Back at 14:00',
      ),
    ]);
  });

  group('orders in progress', () {
    testWidgets('are said on the page', (tester) async {
      await pump(tester, state: busy);

      expect(find.text(en.ordersInProgressWarning(3)), findsOneWidget);
    });

    testWidgets('an app leaving Online: asked first, Cancel sends nothing', (
      tester,
    ) async {
      await pump(tester, state: busy);
      await tapShown(tester, segment(null, en.appStatusOffline));
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pumpAndSettle();

      expect(inDialog(find.text(en.appsStatusConfirmTitle)), findsOneWidget);
      await tester.tap(inDialog(find.text(en.cancel)));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(any()));
      expect(selectedOn(tester, null), {AppStatus.offline});
    });

    testWidgets('confirmed: sent', (tester) async {
      await pump(tester, state: busy);
      await tapShown(tester, segment(ManagedApp.driver, en.appStatusPreview));
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text(en.save)));
      await tester.pumpAndSettle();

      expect(added(), [
        SaveAppsStatusEvent(
          apps: {...online, ManagedApp.driver: AppStatus.preview},
        ),
      ]);
    });

    testWidgets('every app back Online: nothing to ask', (tester) async {
      await pump(
        tester,
        state: showing(
          AppsStatus(apps: every(AppStatus.offline), ordersInProgress: 3),
        ),
      );
      await tapShown(tester, segment(null, en.appStatusOnline));
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(added(), [SaveAppsStatusEvent(apps: online)]);
    });
  });

  testWidgets('saved: the page says so, and has nothing left to save', (
    tester,
  ) async {
    await pump(tester);
    await tapShown(tester, segment(null, en.appStatusOffline));
    await tester.tap(find.widgetWithText(ElevatedButton, en.save));
    await tester.pump();

    final saved = AppsStatus(apps: every(AppStatus.offline));
    states.add(showing(saved).copyWith(saving: true));
    await tester.pump();
    states.add(showing(saved).copyWith(saved: true));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(en.appsStatusSaved), findsOneWidget);
    expect(added().last, const ClearAppsStatusOutcomeEvent());
    expect(selectedOn(tester, null), {AppStatus.offline});
  });

  testWidgets('leaving with a change: asked first, and Discard leaves', (
    tester,
  ) async {
    whenListen(bloc, states.stream, initialState: quiet);
    await pumpOpener<void>(
      tester,
      (context) => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const AppsStatusScreen()),
      ),
      blocs: [BlocProvider<AppsStatusBloc>.value(value: bloc)],
    );
    await tapShown(tester, segment(ManagedApp.store, en.appStatusPreview));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(en.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(en.discard));
    await tester.pumpAndSettle();

    expect(find.byType(AppsStatusScreen), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('a page that cannot be read: why, and a retry', (tester) async {
    await pump(
      tester,
      locale: const Locale('fr'),
      state: const AppsStatusState(
        status: AppsStatusLoad.error,
        errorMessage: 'Request timeout',
      ),
    );
    final fr = lookupAppLocalizations(const Locale('fr'));

    expect(find.text(fr.errorNetworkTimeout), findsOneWidget);
    await tester.tap(find.text(fr.retry));
    await tester.pump();

    expect(added(), [const LoadAppsStatusEvent()]);
  });

  testWidgets('can be read in dark mode, and its question', (tester) async {
    await pump(tester, state: busy, themeMode: ThemeMode.dark);
    expectReadable(tester);

    await tapShown(tester, segment(null, en.appStatusOffline));
    await tester.tap(find.widgetWithText(ElevatedButton, en.save));
    await tester.pumpAndSettle();
    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(tester, locale: locale, state: busy);
      expect(tester.takeException(), isNull);

      await tapShown(tester, segment(null, l10n.appStatusPreview));
      await tester.tap(find.widgetWithText(ElevatedButton, l10n.save));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
