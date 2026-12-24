import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:delivery_manager/features/rain_fee/presentation/screens/rain_fee_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// "Delivery fee in rain" (the owner's ask, 2026-12-17): each zone now, the
/// manager's override of met.no's forecast (sent at once), and the levels,
/// each a fixed extra from so much rain in the hour, sent together with one
/// Save.
void main() {
  late MockRainFeeBloc bloc;
  late StreamController<RainFeeState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  const light = RainFeeLevel(minMmPerHour: 0.5, extraFee: 30);
  const steady = RainFeeLevel(minMmPerHour: 2, extraFee: 60);
  const storm = RainFeeLevel(minMmPerHour: 5, extraFee: 100);
  const zones = [
    RainZoneNow(zoneId: 1, zoneName: 'Alger Centre', mm: 1.4, extra: 30),
    RainZoneNow(zoneId: 2, zoneName: 'Bab Ezzouar', mm: 0, extra: 0),
    RainZoneNow(zoneId: 3, zoneName: 'Oran', mm: null, extra: 0),
  ];
  const page = RainFee(
    enabled: true,
    levels: [light, steady, storm],
    now: zones,
  );
  const loaded = RainFeeState(status: RainFeeStatus.loaded, rainFee: page);
  // A local time, so the page writes 16:30 wherever the test runs
  final forced = RainOverride(
    mmPerHour: 2,
    endsAt: DateTime(2026, 12, 17, 16, 30),
    by: 'Amine',
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockRainFeeBloc();
    states = StreamController<RainFeeState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    RainFeeState state = loaded,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(bloc, states.stream, initialState: state);
    return pumpPage(
      tester,
      const RainFeeScreen(),
      locale: locale,
      themeMode: themeMode,
      settle: state.rainFee != null,
      blocs: [BlocProvider<RainFeeBloc>.value(value: bloc)],
    );
  }

  RainFeeState showing(RainFee rainFee) =>
      RainFeeState(status: RainFeeStatus.loaded, rainFee: rainFee);

  /// The events the page added, oldest first (each read once).
  List<RainFeeEvent> added() =>
      verify(() => bloc.add(captureAny())).captured.cast<RainFeeEvent>();

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  Finder inSnackBar(Finder finder) =>
      find.descendant(of: find.byType(SnackBar), matching: finder);

  /// Scrolls the page to [finder] (a row below the screen is not built
  /// before).
  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byType(RainFeeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );

  /// Taps [finder] once the page is scrolled to it.
  Future<void> tapShown(WidgetTester tester, Finder finder) async {
    await scrollTo(tester, finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  ElevatedButton button(WidgetTester tester, String label) =>
      tester.widget<ElevatedButton>(find.widgetWithText(ElevatedButton, label));

  /// The levels' lines, as the page lists them.
  List<String> levelLines() => [
    for (final level in [0.5, 1.5, 2, 3, 5])
      if (find.text(en.rainLevelTitle('$level')).evaluate().isNotEmpty)
        en.rainLevelTitle('$level'),
  ];

  /// Fills the level form open on the page and taps its OK, written in
  /// [l10n]'s language (English when not given).
  Future<void> fillLevel(
    WidgetTester tester,
    String mm,
    String extra, {
    AppLocalizations? l10n,
  }) async {
    final fields = inDialog(find.byType(TextField));
    await tester.enterText(fields.at(0), mm);
    await tester.enterText(fields.at(1), extra);
    await tester.tap(inDialog(find.text((l10n ?? en).ok)));
    await tester.pumpAndSettle();
  }

  group('now', () {
    testWidgets('each zone: the forecast\'s rain this hour, and what a '
        'delivery there pays for it', (tester) async {
      await pump(tester);

      expect(find.text('Alger Centre'), findsOneWidget);
      expect(find.text(en.rainZoneMm('1.4')), findsOneWidget);
      expect(find.text(en.rainExtra('30', en.currency)), findsWidgets);
      expect(find.text(en.rainZoneDry), findsOneWidget);
      // met.no gave nothing for Oran: said, not taken for a dry hour
      expect(find.text(en.rainZoneUnknown), findsOneWidget);
      expect(find.text(en.rainNoExtra), findsWidgets);
      expect(find.text(en.rainFeeNowHelp), findsOneWidget);
      expect(find.text(en.rainFeeOff), findsNothing);
      expect(find.text(en.rainOverrideTitle), findsNothing);
    });

    testWidgets('switched off: says nothing is added, and where to switch it '
        'on', (tester) async {
      await pump(
        tester,
        state: showing(
          const RainFee(enabled: false, levels: [light], now: zones),
        ),
      );

      expect(find.text(en.rainFeeOff), findsOneWidget);
      // The zones are still shown, for the manager to see first: what a
      // delivery would pay, not what it pays (the banner says the usual fee)
      expect(find.text('Alger Centre'), findsOneWidget);
      expect(find.text(en.rainFeeNowHelpOff), findsOneWidget);
      expect(find.text(en.rainFeeNowHelp), findsNothing);
    });

    testWidgets('no zone switched on: says so', (tester) async {
      await pump(
        tester,
        state: showing(const RainFee(enabled: true, levels: [light], now: [])),
      );

      expect(find.text(en.rainFeeNoZones), findsOneWidget);
    });

    testWidgets('the weather is credited to MET Norway, as its licence asks', (
      tester,
    ) async {
      await pump(tester);
      await scrollTo(tester, find.text(en.rainDataCredit));

      expect(find.text(en.rainDataCredit), findsOneWidget);
    });
  });

  group('the override', () {
    testWidgets('in force: the rain, until when, who set it; Stop ends it', (
      tester,
    ) async {
      await pump(
        tester,
        state: showing(
          RainFee(enabled: true, levels: page.levels, forced: forced, now: zones),
        ),
      );

      expect(find.text(en.rainOverrideTitle), findsOneWidget);
      expect(find.text(en.rainOverrideRain('2', '16:30')), findsOneWidget);
      expect(find.text(en.rainOverrideBy('Amine')), findsOneWidget);
      await tapShown(tester, find.text(en.rainOverrideStop));

      expect(added(), [const StopRainEvent()]);
    });

    testWidgets('forced dry, by an account since erased: says no rain, and '
        'no name', (tester) async {
      await pump(
        tester,
        state: showing(
          RainFee(
            enabled: true,
            levels: page.levels,
            forced: RainOverride(
              mmPerHour: 0,
              endsAt: DateTime(2026, 12, 17, 9, 5),
            ),
            now: zones,
          ),
        ),
      );

      expect(find.text(en.rainOverrideNoRain('09:05')), findsOneWidget);
      expect(find.textContaining(en.rainOverrideBy('')), findsNothing);
    });

    testWidgets('chosen: a saved level, for 3 hours, sent at once', (
      tester,
    ) async {
      await pump(tester);
      await tapShown(tester, find.text(en.rainOverrideButton));

      // Nothing chosen at first: Apply waits for the manager's choice
      expect(button(tester, en.rainOverrideApply).onPressed, isNull);
      // Each level says its extra, as it would apply
      expect(inDialog(find.text(en.rainExtra('60', en.currency))), findsOneWidget);
      await tester.tap(inDialog(find.text(en.rainLevelTitle('2'))));
      await tester.tap(inDialog(find.text(en.rainHours(3))));
      await tester.pump();
      await tester.tap(find.text(en.rainOverrideApply));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(added(), [const ForceRainEvent(mmPerHour: 2, hours: 3)]);
    });

    testWidgets('no rain, for the hour offered first', (tester) async {
      await pump(tester);
      await tapShown(tester, find.text(en.rainOverrideButton));

      await tester.tap(inDialog(find.text(en.rainOverrideNone)));
      await tester.pump();
      await tester.tap(find.text(en.rainOverrideApply));
      await tester.pumpAndSettle();

      expect(added(), [const ForceRainEvent(mmPerHour: 0, hours: 1)]);
    });

    testWidgets('cancelled: nothing sent', (tester) async {
      await pump(tester);
      await tapShown(tester, find.text(en.rainOverrideButton));

      await tester.tap(inDialog(find.text(en.rainLevelTitle('2'))));
      await tester.tap(inDialog(find.text(en.cancel)));
      await tester.pumpAndSettle();

      verifyNever(() => bloc.add(any()));
    });

    testWidgets('set: the page says so once, with the override\'s card', (
      tester,
    ) async {
      await pump(tester);

      states.add(loaded.copyWith(busy: RainFeeAction.force));
      await tester.pump();
      states.add(
        loaded.copyWith(
          rainFee: RainFee(
            enabled: true,
            levels: page.levels,
            forced: forced,
            now: zones,
          ),
          done: RainFeeAction.force,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(inSnackBar(find.text(en.rainOverrideTitle)), findsOneWidget);
      expect(find.text(en.rainOverrideRain('2', '16:30')), findsOneWidget);
      expect(added(), [const ClearRainFeeOutcomeEvent()]);
    });

    testWidgets('stopped: the forecast decides again, the page says', (
      tester,
    ) async {
      final state = showing(
        RainFee(enabled: true, levels: page.levels, forced: forced, now: zones),
      );
      await pump(tester, state: state);

      states.add(state.copyWith(busy: RainFeeAction.stop));
      await tester.pump();
      states.add(loaded.copyWith(done: RainFeeAction.stop));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.rainOverrideStopped), findsOneWidget);
      expect(find.text(en.rainOverrideStop), findsNothing);
    });
  });

  group('a level\'s form', () {
    testWidgets('added: listed by its rain, typed the French way, and Save '
        'sends the levels whole', (tester) async {
      await pump(tester);
      expect(button(tester, en.save).onPressed, isNull);

      await tapShown(tester, find.text(en.addRainLevel));
      expect(inDialog(find.text(en.newRainLevel)), findsOneWidget);
      // A new level has nothing to delete
      expect(find.byTooltip(en.deleteRainLevel), findsNothing);
      await fillLevel(tester, '1,5', '40');

      expect(levelLines(), [
        en.rainLevelTitle('0.5'),
        en.rainLevelTitle('1.5'),
        en.rainLevelTitle('2'),
        en.rainLevelTitle('5'),
      ]);
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pump();

      expect(added(), [
        const SaveRainFeeLevelsEvent([
          light,
          RainFeeLevel(minMmPerHour: 1.5, extraFee: 40),
          steady,
          storm,
        ]),
      ]);
    });

    testWidgets('changed: opened by a tap on its line, its rain moved', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.text(en.rainLevelTitle('2')));
      expect(inDialog(find.text(en.rainLevelEdit)), findsOneWidget);
      await fillLevel(tester, '3', '75');

      expect(find.text(en.rainLevelTitle('2')), findsNothing);
      expect(find.text(en.rainLevelTitle('3')), findsOneWidget);
      expect(find.text(en.rainExtra('75', en.currency)), findsOneWidget);
      expect(button(tester, en.save).onPressed, isNotNull);
    });

    testWidgets('deleted from its form, asked nothing: Save sends the rest', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.text(en.rainLevelTitle('0.5')));
      await tester.tap(find.byTooltip(en.deleteRainLevel));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pump();

      expect(find.text(en.rainLevelTitle('0.5')), findsNothing);
      expect(added(), [
        const SaveRainFeeLevelsEvent([steady, storm]),
      ]);
    });

    testWidgets('every level deleted: rain adds nothing, the page says', (
      tester,
    ) async {
      await pump(
        tester,
        state: showing(const RainFee(enabled: true, levels: [], now: zones)),
      );
      await scrollTo(tester, find.text(en.noRainLevels));

      expect(find.text(en.noRainLevels), findsOneWidget);
    });

    for (final (mm, extra, why) in [
      ('0', '30', en.rainLevelMmOutOfRange),
      ('100.5', '30', en.rainLevelMmOutOfRange),
      ('pluie', '30', en.rainLevelMmOutOfRange),
      ('NaN', '30', en.rainLevelMmOutOfRange),
      // 2 is the steady level's
      ('2', '30', en.rainLevelTaken),
      ('1', '12.5', en.rainLevelExtraOutOfRange),
      ('1', '10000', en.rainLevelExtraOutOfRange),
      ('1', '', en.rainLevelExtraOutOfRange),
    ]) {
      testWidgets('"$mm" mm and "$extra": refused, says why, adds nothing', (
        tester,
      ) async {
        await pump(tester);
        await tapShown(tester, find.text(en.addRainLevel));

        await fillLevel(tester, mm, extra);

        expect(inDialog(find.text(why)), findsOneWidget);
        expect(levelLines(), hasLength(3));
      });
    }

    testWidgets('a heavier rain for less: taken by the form, refused by Save, '
        'which says why and sends nothing until it is put right', (
      tester,
    ) async {
      await pump(tester);

      // Changed in any order: the steady level's +60 above the storm's first
      await tapShown(tester, find.text(en.rainLevelTitle('2')));
      await fillLevel(tester, '2', '120');
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.rainLevelOutOfOrder), findsOneWidget);
      verifyNever(
        () => bloc.add(any(that: isA<SaveRainFeeLevelsEvent>())),
      );

      await tapShown(tester, find.text(en.rainLevelTitle('5')));
      await fillLevel(tester, '5', '120');
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pump();

      expect(added().whereType<SaveRainFeeLevelsEvent>(), [
        const SaveRainFeeLevelsEvent([
          light,
          RainFeeLevel(minMmPerHour: 2, extraFee: 120),
          RainFeeLevel(minMmPerHour: 5, extraFee: 120),
        ]),
      ]);
    });

    testWidgets('its own rain kept: not taken for another level\'s', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.text(en.rainLevelTitle('2')));
      await fillLevel(tester, '2', '65');

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(en.rainExtra('65', en.currency)), findsOneWidget);
    });
  });

  group('the levels sent', () {
    testWidgets('Save waits meanwhile; saved, the page says so', (
      tester,
    ) async {
      await pump(tester);
      await tapShown(tester, find.text(en.rainLevelTitle('5')));
      await fillLevel(tester, '5', '90');
      await tester.tap(find.widgetWithText(ElevatedButton, en.save));
      await tester.pump();

      states.add(loaded.copyWith(busy: RainFeeAction.saveLevels));
      await tester.pump();
      await tester.pump();
      expect(button(tester, en.save).onPressed, isNull);

      const saved = RainFee(
        enabled: true,
        levels: [light, steady, RainFeeLevel(minMmPerHour: 5, extraFee: 90)],
        now: zones,
      );
      states.add(showing(saved).copyWith(done: RainFeeAction.saveLevels));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.rainFeeSaved), findsOneWidget);
      expect(button(tester, en.save).onPressed, isNull);
      expect(added().last, const ClearRainFeeOutcomeEvent());
    });

    testWidgets('refused: the changes stay, and why is said in the manager\'s '
        'language, once', (tester) async {
      await pump(tester, locale: const Locale('fr'));
      await tapShown(tester, find.text(fr.rainLevelTitle('5')));
      final fields = inDialog(find.byType(TextField));
      await tester.enterText(fields.at(1), '90');
      await tester.tap(inDialog(find.text(fr.ok)));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, fr.save));
      await tester.pump();

      states.add(loaded.copyWith(busy: RainFeeAction.saveLevels));
      await tester.pump();
      states.add(loaded.copyWith(actionFailure: 'Network connection error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(fr.errorConnectionError), findsOneWidget);
      expect(added(), [
        const SaveRainFeeLevelsEvent([
          light,
          steady,
          RainFeeLevel(minMmPerHour: 5, extraFee: 90),
        ]),
        const ClearRainFeeOutcomeEvent(),
      ]);
      expect(find.text(fr.rainExtra('90', fr.currency)), findsOneWidget);
      expect(button(tester, fr.save).onPressed, isNotNull);
    });
  });

  group('leaving', () {
    Future<void> openOnAPage(WidgetTester tester) async {
      whenListen(bloc, states.stream, initialState: loaded);
      await pumpOpener<void>(
        tester,
        (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const RainFeeScreen()),
        ),
        blocs: [BlocProvider<RainFeeBloc>.value(value: bloc)],
      );
    }

    Future<void> changeALevel(WidgetTester tester) async {
      await tapShown(tester, find.text(en.rainLevelTitle('5')));
      await fillLevel(tester, '5', '90');
    }

    testWidgets('without a change: nothing to ask', (tester) async {
      await openOnAPage(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(RainFeeScreen), findsNothing);
      expect(find.text(en.unsavedChanges), findsNothing);
    });

    testWidgets('with a change: asked first, and Discard leaves', (
      tester,
    ) async {
      await openOnAPage(tester);
      await changeALevel(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();

      expect(find.byType(RainFeeScreen), findsNothing);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('with a change: Save there sends the levels, and stays', (
      tester,
    ) async {
      await openOnAPage(tester);
      await changeALevel(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(inDialog(find.text(en.save)));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveRainFeeLevelsEvent([
          light,
          steady,
          RainFeeLevel(minMmPerHour: 5, extraFee: 90),
        ]),
      ]);
      expect(find.byType(RainFeeScreen), findsOneWidget);
    });
  });

  testWidgets('a page that cannot be read: why, and a retry', (tester) async {
    await pump(
      tester,
      locale: const Locale('fr'),
      state: const RainFeeState(
        status: RainFeeStatus.error,
        errorMessage: 'Request timeout',
      ),
    );

    expect(find.text(fr.errorNetworkTimeout), findsOneWidget);
    await tester.tap(find.text(fr.retry));
    await tester.pump();

    expect(added(), [const LoadRainFeeEvent()]);
  });

  testWidgets('can be read in dark mode, and its two dialogs', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);

    await tapShown(tester, find.text(en.rainOverrideButton));
    expectReadable(tester);
    await tester.tap(inDialog(find.text(en.cancel)));
    await tester.pumpAndSettle();

    await tapShown(tester, find.text(en.rainLevelTitle('2')));
    expectReadable(tester);
  });

  // An empty field's name stands in the field: it ended in "…" on a phone,
  // as did the help under it
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('a new level\'s form cuts none of its words in '
        '${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(tester, locale: locale);
      await tapShown(tester, find.text(l10n.addRainLevel));

      for (final words in [
        l10n.rainLevelMm,
        l10n.rainLevelMmHelp,
        l10n.rainLevelExtra,
      ]) {
        final text = tester.renderObject<RenderParagraph>(find.text(words));
        expect(text.didExceedMaxLines, isFalse, reason: words);
      }
    });
  }

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      // The longest page: switched off, overridden
      await pump(
        tester,
        locale: locale,
        state: showing(
          RainFee(
            enabled: false,
            levels: page.levels,
            forced: forced,
            now: zones,
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tapShown(tester, find.text(l10n.rainOverrideButton));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(inDialog(find.text(l10n.cancel)));
      await tester.pumpAndSettle();

      await tapShown(tester, find.text(l10n.addRainLevel));
      await fillLevel(tester, '0', '30', l10n: l10n);
      expect(inDialog(find.text(l10n.rainLevelMmOutOfRange)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
