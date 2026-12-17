import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/screens/delivery_fee_sessions_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// "Delivery fee by hour" (the owner's ask, 2026-12-16): the week as the
/// Schedule pages of the driver and restaurant apps draw it, each day with
/// its slots, each slot with its hours, its own price per metre and its
/// switch. Two slots switched on never overlap: the page refuses them before
/// the server does. The week is saved whole, with one Save.
void main() {
  late MockDeliveryFeeSessionsBloc sessions;
  late StreamController<DeliveryFeeSessionsState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  const lunch = DeliveryFeeSession(
    day: 'sunday',
    startTime: '12:00',
    endTime: '14:00',
    pricePerMeter: 0.03,
  );
  const night = DeliveryFeeSession(
    day: 'friday',
    startTime: '22:00',
    endTime: '06:00',
    pricePerMeter: 0.05,
  );
  // Over the night's last hour: switched off, it may be
  const early = DeliveryFeeSession(
    day: 'saturday',
    startTime: '05:00',
    endTime: '07:00',
    pricePerMeter: 0.04,
    isActive: false,
  );
  const loaded = DeliveryFeeSessionsState(
    status: DeliveryFeeSessionsStatus.loaded,
    sessions: [lunch, night, early],
  );
  final nightHours = en.feeSessionHoursNextDay('22:00', '06:00');

  setUpAll(registerFallbacks);

  setUp(() {
    sessions = MockDeliveryFeeSessionsBloc();
    states = StreamController<DeliveryFeeSessionsState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    DeliveryFeeSessionsState state = loaded,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(sessions, states.stream, initialState: state);
    return pumpPage(
      tester,
      const DeliveryFeeSessionsScreen(),
      locale: locale,
      themeMode: themeMode,
      blocs: [BlocProvider<DeliveryFeeSessionsBloc>.value(value: sessions)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<DeliveryFeeSessionsEvent> added() => verify(
    () => sessions.add(captureAny()),
  ).captured.cast<DeliveryFeeSessionsEvent>();

  Finder inForm(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  /// Taps [finder] once the page is scrolled to it.
  Future<void> tapShown(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The slots' switches on the page, in the week's order.
  List<bool> switches(WidgetTester tester) => tester
      .widgetList<Switch>(find.byType(Switch))
      .map((one) => one.value)
      .toList();

  ElevatedButton saveButton(WidgetTester tester, [String? save]) =>
      tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, save ?? en.save),
      );

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ElevatedButton, en.save));
    await tester.pumpAndSettle();
  }

  /// Opens the form of a new slot on the week's day number [day] (0: Sunday).
  Future<void> addOn(WidgetTester tester, int day) =>
      tapShown(tester, find.text(en.addFeeSlot).at(day));

  /// Picks [hour]:[minute] for the form's time field named [label], typed in
  /// the picker's text mode.
  Future<void> pickTime(
    WidgetTester tester,
    String label,
    String hour,
    String minute,
  ) async {
    // The field, not its floating label, which takes no tap
    await tester.tap(
      find.ancestor(
        of: inForm(find.text(label)),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), hour);
    await tester.enterText(fields.at(1), minute);
    // The picker's, not the form's own OK
    await tester.tap(
      find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.text('OK'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typePrice(WidgetTester tester, String price) async {
    await tester.enterText(inForm(find.byType(TextField)), price);
    await tester.pump();
  }

  Future<void> confirmForm(WidgetTester tester) async {
    await tester.tap(inForm(find.text(en.ok)));
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('the week from Sunday: each day its slots, with their hours, '
      'their prices and their switches', (tester) async {
    await pump(tester);

    expect(find.text(en.deliveryFeeSessions), findsOneWidget);
    expect(find.text(en.deliveryFeeSessionsHelp), findsOneWidget);
    const days = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ];
    for (var i = 1; i < days.length; i++) {
      expect(top(tester, days[i]), greaterThan(top(tester, days[i - 1])));
    }
    expect(top(tester, '12:00 – 14:00'), greaterThan(top(tester, 'Sunday')));
    expect(top(tester, '12:00 – 14:00'), lessThan(top(tester, 'Monday')));
    expect(find.text(en.feeSessionPriceText('0.03', 'DZD')), findsOneWidget);
    expect(top(tester, nightHours), greaterThan(top(tester, 'Friday')));
    expect(top(tester, nightHours), lessThan(top(tester, 'Saturday')));
    expect(find.text(en.feeSessionPriceText('0.05', 'DZD')), findsOneWidget);
    expect(top(tester, '05:00 – 07:00'), greaterThan(top(tester, 'Saturday')));
    expect(find.text(en.noFeeSlots), findsNWidgets(4));
    expect(find.text(en.addFeeSlot), findsNWidgets(7));
    expect(switches(tester), [true, true, false]);
  });

  testWidgets('the same hour for both: the whole day', (tester) async {
    await pump(
      tester,
      state: const DeliveryFeeSessionsState(
        status: DeliveryFeeSessionsStatus.loaded,
        sessions: [
          DeliveryFeeSession(
            day: 'saturday',
            startTime: '00:00',
            endTime: '00:00',
            pricePerMeter: 1,
          ),
        ],
      ),
    );

    expect(find.text(en.feeSessionAllDay), findsOneWidget);
    expect(find.text(en.feeSessionPriceText('1', 'DZD')), findsOneWidget);
  });

  testWidgets('the price is written with the dinar of the manager\'s '
      'language', (tester) async {
    await pump(tester, locale: const Locale('ar'));

    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(find.text(ar.feeSessionPriceText('0.05', 'دج')), findsOneWidget);
  });

  testWidgets('nothing changed: nothing to save', (tester) async {
    await pump(tester);

    expect(saveButton(tester).onPressed, isNull);
  });

  group('a switch', () {
    testWidgets('turned off: the week is saved so', (tester) async {
      await pump(tester);

      await tapShown(tester, find.byType(Switch).first);
      expect(switches(tester), [false, true, false]);
      await save(tester);

      expect(added(), [
        SaveDeliveryFeeSessionsEvent([
          lunch.copyWith(isActive: false),
          night,
          early,
        ]),
      ]);
    });

    testWidgets('turned on over a slot switched on: refused, and says which', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.byType(Switch).last);

      expect(
        find.text(en.feeSlotOverlaps('Friday', nightHours)),
        findsOneWidget,
      );
      expect(switches(tester), [true, true, false]);
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('turned on once the other is off: taken', (tester) async {
      await pump(tester);

      await tapShown(tester, find.byType(Switch).at(1));
      await tapShown(tester, find.byType(Switch).last);
      await save(tester);

      expect(added(), [
        SaveDeliveryFeeSessionsEvent([
          lunch,
          night.copyWith(isActive: false),
          early.copyWith(isActive: true),
        ]),
      ]);
    });
  });

  group('a slot\'s form', () {
    testWidgets('a slot added to a day: its hours and its price, typed the '
        'French way, switched on', (tester) async {
      await pump(tester);

      await addOn(tester, 1);
      expect(find.text(en.newFeeSlotOn('Monday')), findsOneWidget);
      await pickTime(tester, en.feeSessionStartsAt, '10', '00');
      await pickTime(tester, en.feeSessionEndsAt, '14', '30');
      expect(inForm(find.text('10:00')), findsOneWidget);
      expect(inForm(find.text('14:30')), findsOneWidget);
      await typePrice(tester, '0,05');
      await confirmForm(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(top(tester, '10:00 – 14:30'), greaterThan(top(tester, 'Monday')));
      expect(top(tester, '10:00 – 14:30'), lessThan(top(tester, 'Tuesday')));
      expect(find.text(en.noFeeSlots), findsNWidgets(3));
      await save(tester);
      expect(added(), [
        const SaveDeliveryFeeSessionsEvent([
          lunch,
          DeliveryFeeSession(
            day: 'monday',
            startTime: '10:00',
            endTime: '14:30',
            pricePerMeter: 0.05,
          ),
          night,
          early,
        ]),
      ]);
    });

    testWidgets('a slot changed keeps its day, and the other slots', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.text('12:00 – 14:00'));
      expect(find.text(en.feeSlotOn('Sunday')), findsOneWidget);
      expect(inForm(find.text('12:00')), findsOneWidget);
      expect(inForm(find.text('14:00')), findsOneWidget);
      // A slot never overlaps itself
      await typePrice(tester, '0.08');
      await confirmForm(tester);

      expect(find.text(en.feeSessionPriceText('0.08', 'DZD')), findsOneWidget);
      await save(tester);
      expect(added(), [
        SaveDeliveryFeeSessionsEvent([
          lunch.copyWith(pricePerMeter: 0.08),
          night,
          early,
        ]),
      ]);
    });

    testWidgets('without its hours: says why, and adds nothing', (
      tester,
    ) async {
      await pump(tester);

      await addOn(tester, 1);
      await typePrice(tester, '0.05');
      await confirmForm(tester);

      expect(find.text(en.feeSessionChooseHours), findsOneWidget);
      await tester.tap(inForm(find.text(en.cancel)));
      await tester.pumpAndSettle();
      expect(find.text(en.noFeeSlots), findsNWidgets(4));
      expect(saveButton(tester).onPressed, isNull);
    });

    for (final price in ['-1', '10000', '']) {
      testWidgets('a price of "$price": from 0 to 9999, as the server takes '
          'it', (tester) async {
        await pump(tester);

        await tapShown(tester, find.text('12:00 – 14:00'));
        await typePrice(tester, price);
        await confirmForm(tester);

        expect(find.text(en.feeSessionPriceOutOfRange), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
      });
    }

    testWidgets('hours over a slot switched on: says which, and adds nothing', (
      tester,
    ) async {
      await pump(tester);

      await addOn(tester, 6);
      await pickTime(tester, en.feeSessionStartsAt, '05', '30');
      await pickTime(tester, en.feeSessionEndsAt, '08', '00');
      await typePrice(tester, '0.05');
      await confirmForm(tester);

      expect(
        inForm(find.text(en.feeSlotOverlaps('Friday', nightHours))),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('switched off in its form, a slot may overlap', (tester) async {
      await pump(tester);

      await addOn(tester, 6);
      await pickTime(tester, en.feeSessionStartsAt, '05', '30');
      await pickTime(tester, en.feeSessionEndsAt, '08', '00');
      await typePrice(tester, '0.05');
      await tester.tap(inForm(find.byType(Switch)));
      await tester.pump();
      expect(inForm(find.text(en.settingOff)), findsOneWidget);
      await confirmForm(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(switches(tester), [true, true, false, false]);
    });

    testWidgets('a slot deleted from its form, then the week saved', (
      tester,
    ) async {
      await pump(tester);

      await tapShown(tester, find.text(nightHours));
      await tester.tap(find.byTooltip(en.deleteFeeSlot));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(nightHours), findsNothing);
      await save(tester);
      expect(added(), [
        const SaveDeliveryFeeSessionsEvent([lunch, early]),
      ]);
    });
  });

  group('the week sent', () {
    testWidgets('Save waits meanwhile; saved, the page says so', (
      tester,
    ) async {
      await pump(tester);
      await tapShown(tester, find.byType(Switch).first);
      await save(tester);

      states.add(loaded.copyWith(saving: true));
      await tester.pump();
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);

      states.add(
        DeliveryFeeSessionsState(
          status: DeliveryFeeSessionsStatus.loaded,
          sessions: [lunch.copyWith(isActive: false), night, early],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.deliveryFeeSessionsSaved), findsOneWidget);
      expect(switches(tester), [false, true, false]);
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('refused: the changes stay, and why is said in the manager\'s '
        'language, once', (tester) async {
      await pump(tester, locale: const Locale('fr'));
      await tapShown(tester, find.byType(Switch).first);
      await tester.tap(find.widgetWithText(ElevatedButton, fr.save));
      await tester.pump();

      states.add(loaded.copyWith(saving: true));
      await tester.pump();
      states.add(loaded.copyWith(actionFailure: 'Network connection error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(fr.errorConnectionError), findsOneWidget);
      expect(added(), [
        SaveDeliveryFeeSessionsEvent([
          lunch.copyWith(isActive: false),
          night,
          early,
        ]),
        const ClearDeliveryFeeSessionFailureEvent(),
      ]);
      expect(switches(tester), [false, true, false]);
      expect(saveButton(tester, fr.save).onPressed, isNotNull);
    });
  });

  group('leaving', () {
    Future<void> openOnAPage(WidgetTester tester) async {
      whenListen(sessions, states.stream, initialState: loaded);
      await pumpOpener<void>(
        tester,
        (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const DeliveryFeeSessionsScreen()),
        ),
        blocs: [BlocProvider<DeliveryFeeSessionsBloc>.value(value: sessions)],
      );
    }

    testWidgets('without a change: nothing to ask', (tester) async {
      await openOnAPage(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(DeliveryFeeSessionsScreen), findsNothing);
      expect(find.text(en.unsavedChanges), findsNothing);
    });

    testWidgets('with a change: asked first, and Discard leaves', (
      tester,
    ) async {
      await openOnAPage(tester);
      await tapShown(tester, find.byType(Switch).first);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();

      expect(find.byType(DeliveryFeeSessionsScreen), findsNothing);
      verifyNever(() => sessions.add(any()));
    });

    testWidgets('with a change: Save there sends the week, and stays', (
      tester,
    ) async {
      await openOnAPage(tester);
      await tapShown(tester, find.byType(Switch).first);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(inForm(find.text(en.save)));
      await tester.pumpAndSettle();

      expect(added(), [
        SaveDeliveryFeeSessionsEvent([
          lunch.copyWith(isActive: false),
          night,
          early,
        ]),
      ]);
      expect(find.byType(DeliveryFeeSessionsScreen), findsOneWidget);
    });
  });

  testWidgets('a week that cannot be read: why, and a retry', (tester) async {
    await pump(
      tester,
      locale: const Locale('fr'),
      state: const DeliveryFeeSessionsState(
        status: DeliveryFeeSessionsStatus.error,
        errorMessage: 'Request timeout',
      ),
    );

    expect(find.text(fr.errorNetworkTimeout), findsOneWidget);
    await tester.tap(find.text(fr.retry));
    await tester.pump();

    expect(added(), [const LoadDeliveryFeeSessionsEvent()]);
  });

  testWidgets('can be read in dark mode, and its form', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);

    await tapShown(tester, find.text('12:00 – 14:00'));
    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      await pump(tester, locale: locale);
      expect(tester.takeException(), isNull);
      if (locale.languageCode == 'fr') {
        // A day's name starts a line: capitalised, as the Schedule pages
        expect(find.text('Dimanche'), findsOneWidget);
      }

      // The longest sentence: a switch refused
      await tapShown(tester, find.byType(Switch).last);
      expect(tester.takeException(), isNull);

      await tapShown(tester, find.text('12:00 – 14:00'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
