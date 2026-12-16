import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/widgets/zones_map.dart';
import 'package:delivery_manager/features/delivery_areas/data/models/delivery_area_model.dart';
import 'package:delivery_manager/features/delivery_areas/domain/entities/delivery_area.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_bloc.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_event.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/controller/delivery_areas_state.dart';
import 'package:delivery_manager/features/delivery_areas/presentation/screens/delivery_areas_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// "Delivery Zones": where customers can order, each zone on or off, made,
/// changed and deleted here. The app had no page for them (decision 4 of
/// manager_suite_report.md): a manager could not open a zone or close one.
void main() {
  late MockDeliveryAreasBloc zones;
  late StreamController<DeliveryAreasState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  DeliveryArea zone(int id, String name, {bool on = true, String? about}) =>
      DeliveryAreaModel.fromJson(
        deliveryAreaJson(id: id, name: name, isActive: on, description: about),
      );

  final centre = zone(1, 'Alger Centre', about: 'The Grande Poste');
  final hydra = zone(2, 'Hydra', on: false);
  final loaded = DeliveryAreasState(
    status: DeliveryAreasStatus.loaded,
    areas: [centre, hydra],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    zones = MockDeliveryAreasBloc();
    states = StreamController<DeliveryAreasState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    DeliveryAreasState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(zones, states.stream, initialState: state ?? loaded);
    return pumpPage(
      tester,
      const DeliveryAreasScreen(),
      locale: locale,
      themeMode: themeMode,
      blocs: [BlocProvider<DeliveryAreasBloc>.value(value: zones)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<DeliveryAreasEvent> added() =>
      verify(() => zones.add(captureAny())).captured.cast<DeliveryAreasEvent>();

  /// Fills the form's fields, in order: name, description, latitude,
  /// longitude, radius.
  Future<void> fill(WidgetTester tester, List<String> texts) async {
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    for (var i = 0; i < texts.length; i++) {
      await tester.enterText(fields.at(i), texts[i]);
    }
    await tester.pump();
  }

  testWidgets('each zone: its name, whether customers can order there, its '
      'centre and radius', (tester) async {
    await pump(tester);

    expect(find.text('Delivery Zones'), findsOneWidget);
    expect(find.text(en.deliveryAreasHelp), findsOneWidget);
    expect(find.text('Alger Centre'), findsOneWidget);
    expect(find.text('The Grande Poste'), findsOneWidget);
    expect(find.text(en.deliveryAreaOn), findsOneWidget);
    expect(find.text(en.deliveryAreaOff), findsOneWidget);
    expect(find.text('5.0 km'), findsNWidgets(2));
    expect(find.textContaining('36.7538'), findsNothing, reason: 'no coordinates');
  });

  testWidgets('a zone is switched off or on with its switch', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(added(), [const SwitchDeliveryAreaEvent(1)]);
  });

  testWidgets('while it is sent, its switch waits', (tester) async {
    await pump(tester, state: loaded.copyWith(busyId: 1));

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.first.onChanged, isNull);
    expect(switches.last.onChanged, isNotNull);
  });

  group('the form', () {
    testWidgets('a new zone, typed the French way or in Arabic digits', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text(en.addDeliveryArea), findsOneWidget);
      await fill(tester, ['Bab Ezzouar', '', '36,7167', '3,1833', '٢٫٥']);
      await tester.tap(find.text(en.create));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveDeliveryAreaEvent(
          DeliveryAreaDraft(
            name: 'Bab Ezzouar',
            latitude: 36.7167,
            longitude: 3.1833,
            radiusKm: 2.5,
          ),
        ),
      ]);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a zone changed keeps its id and whether it is on', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Hydra'));
      await tester.pumpAndSettle();
      expect(find.text(en.editDeliveryArea), findsOneWidget);
      await fill(tester, ['Hydra et Ben Aknoun', 'Up the hill']);
      await tester.tap(find.text(en.update));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveDeliveryAreaEvent(
          DeliveryAreaDraft(
            id: 2,
            name: 'Hydra et Ben Aknoun',
            description: 'Up the hill',
            latitude: 36.7538,
            longitude: 3.0588,
            radiusKm: 5,
            isActive: false,
          ),
        ),
      ]);
    });

    for (final (what, texts, said) in [
      ('without a name', ['', '', '36.7', '3.1', '2'], 'zoneNameIsRequired'),
      (
        'with no place',
        ['Bab Ezzouar', '', '136.7', '3.1', '2'],
        'coordinatesInvalid',
      ),
      (
        'with a radius the server refuses',
        ['Bab Ezzouar', '', '36.7', '3.1', '0'],
        'radiusOutOfRange',
      ),
    ]) {
      testWidgets('$what: says why, and sends nothing', (tester) async {
        await pump(tester);

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await fill(tester, texts);
        await tester.tap(find.text(en.create));
        await tester.pumpAndSettle();

        final sentence = switch (said) {
          'zoneNameIsRequired' => en.zoneNameIsRequired,
          'coordinatesInvalid' => en.coordinatesInvalid,
          _ => en.radiusOutOfRange,
        };
        expect(find.text(sentence), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
        verifyNever(() => zones.add(any()));
      });
    }
  });

  testWidgets('a zone is deleted after a question naming it', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(PopupMenuButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.delete));
    await tester.pumpAndSettle();
    expect(
      find.text(en.deleteDeliveryAreaConfirmation('Hydra')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(en.delete),
      ),
    );
    await tester.pumpAndSettle();

    expect(added(), [const DeleteDeliveryAreaEvent(2)]);
  });

  testWidgets('a failed action is said in the manager\'s language, once', (
    tester,
  ) async {
    await pump(tester, locale: const Locale('fr'));

    states.add(loaded.copyWith(actionFailure: 'Network connection error'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(fr.errorConnectionError), findsOneWidget);
    expect(added(), [const ClearDeliveryAreaFailureEvent()]);
    expect(find.text('Alger Centre'), findsOneWidget);
  });

  testWidgets('no zone yet: no customer can order, and one can be made', (
    tester,
  ) async {
    await pump(
      tester,
      state: const DeliveryAreasState(status: DeliveryAreasStatus.loaded),
    );

    expect(find.text(en.noDeliveryAreasYet), findsOneWidget);
    await tester.tap(find.text(en.addDeliveryArea));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('zones that cannot be read: why, and a retry', (tester) async {
    await pump(
      tester,
      locale: const Locale('fr'),
      state: const DeliveryAreasState(
        status: DeliveryAreasStatus.error,
        errorMessage: 'Request timeout',
      ),
    );

    expect(find.text(fr.errorNetworkTimeout), findsOneWidget);
    await tester.tap(find.text(fr.retry));
    await tester.pump();

    expect(added(), [const LoadDeliveryAreasEvent()]);
  });

  // The owner's ask, 2026-11-21: the zones drawn on a map (ZonesMap's own
  // test covers the drawing; here, what the page sends)
  group('the map', () {
    // Apart, so their name tags don't overlap (a tap on a covered one fails)
    final hydraApart = DeliveryAreaModel.fromJson(
      deliveryAreaJson(
        id: 2,
        name: 'Hydra',
        description: null,
        latitude: '36.73000000',
        longitude: '3.01000000',
        isActive: false,
      ),
    );
    final apart = DeliveryAreasState(
      status: DeliveryAreasStatus.loaded,
      areas: [centre, hydraApart],
    );

    Future<void> openMap(WidgetTester tester) async {
      await pump(tester, state: apart);
      await tester.tap(find.byTooltip(en.drawZonesOnMap));
      await tester.pumpAndSettle();
    }

    Future<void> press(WidgetTester tester, String tooltip) async {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
    }

    /// Every circle drawn (the chosen one is on a layer of its own).
    Iterable<CircleMarker> circles(WidgetTester tester) => tester
        .widgetList<CircleLayer>(find.byType(CircleLayer))
        .expand((layer) => layer.circles);

    /// Where the circle being drawn is (the thickest border).
    LatLng drawn(WidgetTester tester) => circles(
      tester,
    ).singleWhere((circle) => circle.borderStrokeWidth == 6).point;

    testWidgets('opens on every zone', (tester) async {
      await openMap(tester);

      expect(find.byType(ZonesMap), findsOneWidget);
      expect(circles(tester), hasLength(2));
      expect(find.text('Alger Centre'), findsOneWidget);
      expect(find.text('Hydra'), findsOneWidget);
    });

    testWidgets('a zone moved there is sent at once, the rest of it kept', (
      tester,
    ) async {
      await openMap(tester);

      await tester.tap(find.text('Hydra'));
      await tester.pumpAndSettle();
      // A tap on an empty corner of the map, counted once the double-tap
      // window has passed
      await tester.tapAt(
        tester.getBottomLeft(find.byType(FlutterMap)) + const Offset(40, -60),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      final moved = drawn(tester);
      await press(tester, en.save);

      expect(added(), [
        SaveDeliveryAreaEvent(
          DeliveryAreaDraft(
            id: 2,
            name: 'Hydra',
            latitude: moved.latitude,
            longitude: moved.longitude,
            radiusKm: 5,
            isActive: false,
          ),
        ),
      ]);
      expect(moved, isNot(const LatLng(36.73, 3.01)));
    });

    testWidgets('a circle drawn there is named in the form, its centre and '
        'radius filled in', (tester) async {
      await openMap(tester);

      await press(tester, en.newCircle);
      await press(tester, en.circleLarger);
      final at = drawn(tester);
      await press(tester, en.save);

      expect(find.text(en.addDeliveryArea), findsOneWidget);
      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      String filled(int index) =>
          tester.widget<TextField>(fields.at(index)).controller!.text;
      expect(
        [filled(2), filled(3), filled(4)],
        ['${at.latitude}', '${at.longitude}', '1.5'],
      );
      await tester.enterText(fields.first, 'Kouba');
      await tester.tap(find.text(en.create));
      await tester.pumpAndSettle();

      expect(added(), [
        SaveDeliveryAreaEvent(
          DeliveryAreaDraft(
            name: 'Kouba',
            latitude: at.latitude,
            longitude: at.longitude,
            radiusKm: 1.5,
          ),
        ),
      ]);
    });

    testWidgets('a zone deleted there is asked about first', (tester) async {
      await openMap(tester);

      await tester.tap(find.text('Hydra'));
      await tester.pumpAndSettle();
      await press(tester, en.delete);
      expect(
        find.text(en.deleteDeliveryAreaConfirmation('Hydra')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(en.delete),
        ),
      );
      await tester.pumpAndSettle();

      expect(added(), [const DeleteDeliveryAreaEvent(2)]);
    });

    testWidgets('a failed save is said on the map', (tester) async {
      await openMap(tester);

      states.add(apart.copyWith(actionFailure: 'Network connection error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(find.byType(ZonesMap), findsOneWidget);
    });
  });

  group('can be read', () {
    testWidgets('in dark mode, and its form', (tester) async {
      await pump(tester, themeMode: ThemeMode.dark);
      expectReadable(tester);

      await tester.tap(find.text('Hydra'));
      await tester.pumpAndSettle();
      expectReadable(tester);
    });
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      await pump(tester, locale: locale);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
