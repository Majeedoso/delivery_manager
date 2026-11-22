import 'package:delivery_manager/core/widgets/zones_map.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import '../../helpers/locator.dart';
import '../../helpers/pump.dart';
import '../../helpers/readable.dart';

/// The zones drawn on a map (the owner's ask, 2026-11-21): a new circle, a
/// zone chosen by its name, moved by a tap on the map, sized with − and + or
/// a typed radius. Nothing is sent before Save, and a change not saved is
/// asked about before it is lost.
///
/// Tests have no network: flutter_map prints a ClientException for each map
/// tile it could not fetch. That noise is expected.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  const centre = ZoneCircle(
    id: 1,
    name: 'Alger Centre',
    centre: LatLng(36.7538, 3.0588),
    radiusKm: 2,
  );
  // Far enough from Alger Centre that the two name tags never overlap (a tap
  // on a covered tag fails its test)
  const hydra = ZoneCircle(
    id: 2,
    name: 'Hydra',
    centre: LatLng(36.73, 3.01),
    radiusKm: 1.5,
    isActive: false,
  );
  // Zones some 3,000 km apart: the map opens zoomed out, a circle there
  // smaller than its name
  const farApart = [
    ZoneCircle(
      id: 1,
      name: 'Tiaret',
      centre: LatLng(36.2535, 0.9166),
      radiusKm: 2,
    ),
    ZoneCircle(id: 2, name: 'Far south', centre: LatLng(10, 10), radiusKm: 5),
  ];

  late ValueNotifier<List<ZoneCircle>> zones;
  late List<(ZoneCircle?, LatLng, double)> saved;
  late List<ZoneCircle> deleted;

  setUp(() {
    zones = ValueNotifier([centre, hydra]);
    saved = [];
    deleted = [];
  });

  tearDown(() => zones.dispose());

  Widget map() => ValueListenableBuilder(
    valueListenable: zones,
    builder: (context, list, _) => ZonesMap(
      zones: list,
      color: Colors.green.shade800,
      onSave: (zone, at, km) => saved.add((zone, at, km)),
      onDelete: deleted.add,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpPage(
    tester,
    Scaffold(body: map()),
    locale: locale,
    themeMode: themeMode,
  );

  /// Every circle drawn: the zones', then the chosen one (its own layer).
  List<CircleMarker> circles(WidgetTester tester) => tester
      .widgetList<CircleLayer>(find.byType(CircleLayer))
      .expand((layer) => layer.circles)
      .toList();

  /// The circle being drawn: the thickest border.
  CircleMarker? chosen(WidgetTester tester) => circles(
    tester,
  ).where((circle) => circle.borderStrokeWidth == 6).firstOrNull;

  MapCamera camera(WidgetTester tester) =>
      MapCamera.of(tester.element(find.byType(CircleLayer).first));

  /// Where [point] is on the screen.
  Offset onScreen(WidgetTester tester, LatLng point) {
    final at = camera(tester).latLngToScreenPoint(point);
    return tester.getTopLeft(find.byType(FlutterMap)) + Offset(at.x, at.y);
  }

  final resizeDot = find.byKey(const ValueKey('zones_map.resize'));

  VoidCallback? button(WidgetTester tester, IconData icon) => tester
      .widget<IconButton>(find.widgetWithIcon(IconButton, icon))
      .onPressed;

  Future<void> press(WidgetTester tester, String tooltip) async {
    await tester.tap(find.byTooltip(tooltip));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String zone) async {
    await tester.tap(find.text(zone));
    await tester.pumpAndSettle();
  }

  /// A tap on an empty corner of the map: it counts once the double-tap
  /// (zoom) window has passed.
  Future<void> tapMap(WidgetTester tester) async {
    await tester.tapAt(
      tester.getBottomLeft(find.byType(FlutterMap)) + const Offset(40, -60),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
  }

  testWidgets('each zone where it is, named; one switched off is grey; the '
      'borders are thick', (tester) async {
    await pump(tester);

    expect(circles(tester), hasLength(2));
    expect(circles(tester).map((circle) => circle.borderStrokeWidth), [4, 4]);
    expect(circles(tester).first.point, centre.centre);
    expect(circles(tester).first.radius, 2000);
    expect(
      circles(tester).last.borderColor.withValues(alpha: 1),
      const Color(0xFF616161),
    );
    expect(find.text('Alger Centre'), findsOneWidget);
    expect(find.text('Hydra'), findsOneWidget);
    expect(find.text(en.mapHintPick), findsOneWidget);

    // Nothing chosen: only a new circle can be drawn
    expect(button(tester, Icons.add_circle_outline), isNotNull);
    for (final icon in [
      Icons.delete_outline,
      Icons.remove,
      Icons.straighten,
      Icons.add,
      Icons.check,
      Icons.close,
    ]) {
      expect(button(tester, icon), isNull, reason: '$icon');
    }
  });

  testWidgets('a new circle: at the middle of the map, 1 km; − and + size '
      'it; Save hands it to the page, with no zone', (tester) async {
    await pump(tester);
    final middle = camera(tester).center;

    await press(tester, en.newCircle);
    expect(chosen(tester)!.radius, 1000);
    expect(chosen(tester)!.point.latitude, closeTo(middle.latitude, 1e-6));
    expect(chosen(tester)!.point.longitude, closeTo(middle.longitude, 1e-6));
    expect(find.text('${en.newCircle} · 1.0 ${en.km}'), findsOneWidget);
    expect(find.text(en.mapHintMove), findsOneWidget);

    await press(tester, en.circleLarger);
    await press(tester, en.circleLarger);
    await press(tester, en.circleSmaller);
    expect(chosen(tester)!.radius, 1500);
    expect(find.text('${en.newCircle} · 1.5 ${en.km}'), findsOneWidget);

    await press(tester, en.save);
    expect(saved, hasLength(1));
    expect(saved.single.$1, isNull);
    expect(saved.single.$2, chosen(tester)!.point);
    expect(saved.single.$3, 1.5);
  });

  testWidgets('a zone chosen by its name, moved by a tap on the map, is '
      'saved with its new centre', (tester) async {
    await pump(tester);

    await choose(tester, 'Alger Centre');
    expect(find.text('Alger Centre · 2.0 ${en.km}'), findsOneWidget);
    expect(button(tester, Icons.check), isNull, reason: 'nothing changed');

    await tapMap(tester);
    final moved = chosen(tester)!.point;
    expect(moved, isNot(centre.centre));

    await press(tester, en.save);
    expect(saved, [(centre, moved, 2.0)]);
  });

  group('a finger', () {
    testWidgets('on the chosen circle drags it; the map stays', (tester) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      final view = camera(tester).center;
      final before = camera(tester).latLngToScreenPoint(chosen(tester)!.point);

      // On its name, which lets the finger through to the circle
      await tester.dragFrom(
        tester.getCenter(find.text('Alger Centre')),
        const Offset(60, 40),
      );
      await tester.pumpAndSettle();

      expect(camera(tester).center, view);
      final after = camera(tester).latLngToScreenPoint(chosen(tester)!.point);
      expect(after.x - before.x, closeTo(60, 1));
      expect(after.y - before.y, closeTo(40, 1));
      expect(find.byIcon(Icons.open_with), findsOneWidget);

      await press(tester, en.save);
      expect(saved, [(centre, chosen(tester)!.point, 2.0)]);
    });

    // Seen on the emulator: a new circle drawn on another zone's name was
    // dragged by that name's tap area, and the map panned instead
    testWidgets('on the chosen circle drags it, even on another zone\'s name', (
      tester,
    ) async {
      zones.value = [centre];
      await pump(tester);
      await press(tester, en.newCircle);
      final view = camera(tester).center;
      final before = camera(tester).latLngToScreenPoint(chosen(tester)!.point);

      // The new circle is at the middle of the map: on Alger Centre's name
      await tester.dragFrom(
        tester.getCenter(find.text('Alger Centre')),
        const Offset(-50, 70),
      );
      await tester.pumpAndSettle();

      expect(camera(tester).center, view);
      final after = camera(tester).latLngToScreenPoint(chosen(tester)!.point);
      expect(after.x - before.x, closeTo(-50, 1));
      expect(after.y - before.y, closeTo(70, 1));
      expect(find.text('${en.newCircle} · 1.0 ${en.km}'), findsOneWidget);
    });

    // Seen on the emulator: zones far apart open zoomed out, a circle there
    // smaller than its name, and a finger on the name panned the map
    testWidgets('on the name of a circle smaller than it drags the circle', (
      tester,
    ) async {
      zones.value = farApart;
      await pump(tester);
      await choose(tester, 'Tiaret');
      final view = camera(tester).center;
      final before = camera(tester).latLngToScreenPoint(chosen(tester)!.point);

      await tester.dragFrom(
        tester.getCenter(find.text('Tiaret')),
        const Offset(30, 40),
      );
      await tester.pumpAndSettle();

      expect(camera(tester).center, view);
      final after = camera(tester).latLngToScreenPoint(chosen(tester)!.point);
      expect(after.x - before.x, closeTo(30, 1));
      expect(after.y - before.y, closeTo(40, 1));
    });

    testWidgets('anywhere else pans the map; the circle stays', (tester) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      final view = camera(tester).center;

      await tester.dragFrom(
        tester.getBottomLeft(find.byType(FlutterMap)) + const Offset(40, -60),
        const Offset(80, 0),
      );
      await tester.pumpAndSettle();

      expect(camera(tester).center, isNot(view));
      expect(chosen(tester)!.point, centre.centre);
      expect(button(tester, Icons.check), isNull, reason: 'nothing changed');
    });

    testWidgets('on the dot at its edge changes its radius; the centre and '
        'the map stay', (tester) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      final view = camera(tester).center;
      final from = tester.getCenter(resizeDot);

      // Out along its line from the centre: the dot follows the finger
      await tester.dragFrom(from, const Offset(30, 30));
      await tester.pumpAndSettle();

      expect(camera(tester).center, view);
      expect(chosen(tester)!.point, centre.centre);
      expect(chosen(tester)!.radius, greaterThan(2900));
      expect(
        (tester.getCenter(resizeDot) - (from + const Offset(30, 30))).distance,
        lessThan(2),
      );
      expect(button(tester, Icons.check), isNotNull);
    });

    testWidgets('the dot is not shown on a circle too small to keep it '
        'apart from the name', (tester) async {
      zones.value = farApart;
      await pump(tester);

      await choose(tester, 'Tiaret');

      expect(resizeDot, findsNothing);
    });

    testWidgets('a tap in the chosen circle puts its centre there', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      // Below its name, inside the circle
      final at = onScreen(tester, centre.centre) + const Offset(0, 40);

      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(
        (onScreen(tester, chosen(tester)!.point) - at).distance,
        lessThan(1),
      );
    });

    testWidgets('a tap on the chosen circle\'s name moves nothing', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');

      await tester.tap(find.text('Alger Centre'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(chosen(tester)!.point, centre.centre);
    });
  });

  // The owner's ask: a pinch zooms the map, wherever its fingers land
  group('two fingers', () {
    /// Two fingers 50 px apart, one above the other, spread 80 px more.
    Future<void> pinch(WidgetTester tester, Offset top, Offset bottom) async {
      final one = await tester.startGesture(top);
      final two = await tester.startGesture(bottom);
      for (var step = 0; step < 4; step++) {
        await one.moveBy(const Offset(0, -10));
        await two.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await one.up();
      await two.up();
      await tester.pumpAndSettle();
    }

    testWidgets('on the chosen circle zoom the map; the circle stays', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      final zoom = camera(tester).zoom;
      final middle = onScreen(tester, centre.centre);

      // Above and below its name, inside the circle
      await pinch(
        tester,
        middle - const Offset(0, 25),
        middle + const Offset(0, 25),
      );

      expect(camera(tester).zoom, greaterThan(zoom + 0.3));
      expect(chosen(tester)!.point, centre.centre);
      expect(chosen(tester)!.radius, 2000);
    });

    testWidgets('one on the chosen circle and one beside it zoom the map too', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      final zoom = camera(tester).zoom;
      final middle = onScreen(tester, centre.centre);

      await pinch(
        tester,
        middle - const Offset(0, 25),
        middle + const Offset(0, 160),
      );

      expect(camera(tester).zoom, greaterThan(zoom + 0.1));
      expect(chosen(tester)!.point, centre.centre);
    });
  });

  testWidgets('a tap on the map with no circle chosen moves nothing', (
    tester,
  ) async {
    await pump(tester);

    await tapMap(tester);

    expect(chosen(tester), isNull);
    expect(circles(tester).first.point, centre.centre);
  });

  group('a radius typed', () {
    for (final typed in ['2,5', '٢٫٥', '2.5']) {
      testWidgets('"$typed" is 2.5 km', (tester) async {
        await pump(tester);
        await choose(tester, 'Alger Centre');

        await press(tester, en.radiusKm);
        await tester.enterText(find.byType(TextField), typed);
        await tester.tap(find.text(en.ok));
        await tester.pumpAndSettle();

        expect(chosen(tester)!.radius, 2500);
        expect(find.text('Alger Centre · 2.5 ${en.km}'), findsOneWidget);
      });
    }

    for (final typed in ['0', '150', 'abc']) {
      testWidgets('"$typed": says why, and the radius stays', (tester) async {
        await pump(tester);
        await choose(tester, 'Alger Centre');

        await press(tester, en.radiusKm);
        await tester.enterText(find.byType(TextField), typed);
        await tester.tap(find.text(en.ok));
        await tester.pumpAndSettle();

        expect(find.text(en.radiusOutOfRange), findsOneWidget);
        await tester.tap(find.text(en.cancel));
        await tester.pumpAndSettle();
        expect(chosen(tester)!.radius, 2000);
      });
    }
  });

  testWidgets('Cancel puts the zone back as it was saved', (tester) async {
    await pump(tester);
    await choose(tester, 'Alger Centre');
    await press(tester, en.circleLarger);
    await tapMap(tester);

    await press(tester, en.cancel);

    expect(chosen(tester), isNull);
    expect(circles(tester).first.point, centre.centre);
    expect(circles(tester).first.radius, 2000);
    expect(saved, isEmpty);
  });

  group('Delete', () {
    testWidgets('a saved zone: the page is asked to delete it', (tester) async {
      await pump(tester);
      await choose(tester, 'Hydra');

      await press(tester, en.delete);

      expect(deleted, [hydra]);
    });

    testWidgets('a new circle: it simply goes', (tester) async {
      await pump(tester);
      await press(tester, en.newCircle);

      await press(tester, en.delete);

      expect(chosen(tester), isNull);
      expect(circles(tester), hasLength(2));
      expect(deleted, isEmpty);
    });
  });

  group('what the page did', () {
    testWidgets('the new circle it saved is that zone, nothing left to save', (
      tester,
    ) async {
      await pump(tester);
      await press(tester, en.newCircle);
      final drawn = chosen(tester)!;

      zones.value = [
        ...zones.value,
        ZoneCircle(
          id: 9,
          name: 'Kouba',
          centre: drawn.point,
          radiusKm: drawn.radius / 1000,
        ),
      ];
      await tester.pumpAndSettle();

      expect(find.text('Kouba · 1.0 ${en.km}'), findsOneWidget);
      expect(button(tester, Icons.check), isNull);
      expect(circles(tester), hasLength(3));
    });

    testWidgets('a zone it saved as moved has nothing left to save', (
      tester,
    ) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      await press(tester, en.circleLarger);
      expect(button(tester, Icons.check), isNotNull);

      // The server keeps 2 decimals of a km: 2.50 comes back
      zones.value = [
        const ZoneCircle(
          id: 1,
          name: 'Alger Centre',
          centre: LatLng(36.7538, 3.0588),
          radiusKm: 2.50,
        ),
        hydra,
      ];
      await tester.pumpAndSettle();

      expect(button(tester, Icons.check), isNull);
      expect(chosen(tester)!.radius, 2500);
    });

    testWidgets('a zone it deleted is no longer chosen', (tester) async {
      await pump(tester);
      await choose(tester, 'Hydra');

      zones.value = [centre];
      await tester.pumpAndSettle();

      expect(chosen(tester), isNull);
      expect(find.text(en.mapHintPick), findsOneWidget);
      expect(button(tester, Icons.delete_outline), isNull);
    });
  });

  group('a change not saved', () {
    Future<Future<void>> openOnAPage(WidgetTester tester) => pumpOpener<void>(
      tester,
      (context) => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Zones')),
            body: map(),
          ),
        ),
      ),
    );

    testWidgets('leaving without one: nothing to ask', (tester) async {
      await openOnAPage(tester);
      await choose(tester, 'Alger Centre');

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ZonesMap), findsNothing);
      expect(find.text(en.unsavedChanges), findsNothing);
    });

    testWidgets('leaving: asked first, and Discard leaves', (tester) async {
      await openOnAPage(tester);
      await choose(tester, 'Alger Centre');
      await press(tester, en.circleLarger);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();

      expect(find.byType(ZonesMap), findsNothing);
      expect(saved, isEmpty);
    });

    testWidgets('leaving: Save saves it, and stays', (tester) async {
      await openOnAPage(tester);
      await choose(tester, 'Alger Centre');
      await press(tester, en.circleLarger);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(saved, [(centre, centre.centre, 2.5)]);
      expect(find.byType(ZonesMap), findsOneWidget);
    });

    testWidgets('choosing another zone asks first', (tester) async {
      await pump(tester);
      await choose(tester, 'Alger Centre');
      await press(tester, en.circleLarger);

      await choose(tester, 'Hydra');
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();

      expect(find.text('Hydra · 1.5 ${en.km}'), findsOneWidget);
      expect(circles(tester).first.radius, 2000, reason: 'Alger Centre back');
    });
  });

  // Seen on the emulator: with zones far apart, the northern one's name
  // opened under the hint over the map, where no tap reached it
  testWidgets('opens with every zone\'s name clear of the hint', (
    tester,
  ) async {
    zones.value = farApart;
    await pump(tester);

    Rect hint(String text) => tester.getRect(
      find.ancestor(of: find.text(text), matching: find.byType(Material)).first,
    );
    expect(
      hint(en.mapHintPick).overlaps(tester.getRect(find.text('Tiaret'))),
      isFalse,
    );

    await choose(tester, 'Tiaret');
    expect(find.text('Tiaret · 2.0 ${en.km}'), findsOneWidget);
    expect(
      hint(en.mapHintMove).overlaps(tester.getRect(find.text('Tiaret'))),
      isFalse,
      reason: 'the hint grows once a circle is chosen',
    );
  });

  testWidgets('the buttons beside the map zoom in, out, and show every zone', (
    tester,
  ) async {
    await pump(tester);
    final whole = camera(tester).zoom;

    await press(tester, en.zoomIn);
    expect(camera(tester).zoom, closeTo(whole + 1, 1e-9));
    await press(tester, en.zoomIn);
    await press(tester, en.zoomOut);
    expect(camera(tester).zoom, closeTo(whole + 1, 1e-9));

    await press(tester, en.showAllZones);
    expect(camera(tester).zoom, closeTo(whole, 1e-9));
  });

  group('the map\'s token', () {
    String? tilesUrl(WidgetTester tester) => tester
        .widgetList<TileLayer>(find.byType(TileLayer))
        .map((layer) => layer.urlTemplate)
        .firstOrNull;

    testWidgets('comes from the server\'s settings, asked again on opening', (
      tester,
    ) async {
      publicSettings.next = {'app_mapbox_access_token': 'pk.changed'};

      await pump(tester);

      expect(tilesUrl(tester), endsWith('?access_token=pk.changed'));
      expect(publicSettings.refreshes, 1);
    });

    testWidgets('without one, no tile is asked for; the zones are drawn', (
      tester,
    ) async {
      publicSettings.values.remove('app_mapbox_access_token');

      await pump(tester);

      expect(find.byType(TileLayer), findsNothing);
      expect(circles(tester), hasLength(2));
    });
  });

  test('− and + go by 100 m under 1 km, by 500 m from 1 km, from 0.1 to '
      '100 km', () {
    for (final (km, larger, next) in [
      (1.0, true, 1.5),
      (1.5, false, 1.0),
      (1.0, false, 0.9),
      (0.9, true, 1.0),
      (0.3, false, 0.2),
      (0.1, false, 0.1),
      (99.8, true, 100.0),
      (100.0, true, 100.0),
      (2.34, true, 2.8),
    ]) {
      expect(
        ZonesMap.resized(km, larger: larger),
        next,
        reason: '$km ${larger ? '+' : '−'}',
      );
    }
  });

  testWidgets('can be read in dark mode, a zone chosen', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    await choose(tester, 'Hydra');

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}, a zone chosen, and '
        'its radius typed', (tester) async {
      final words = lookupAppLocalizations(locale);
      await pump(tester, locale: locale);
      expect(tester.takeException(), isNull);

      await choose(tester, 'Alger Centre');
      expect(tester.takeException(), isNull);

      await press(tester, words.radiusKm);
      expect(tester.takeException(), isNull);
      expect(find.text(words.ok), findsOneWidget);
    });
  }
}
