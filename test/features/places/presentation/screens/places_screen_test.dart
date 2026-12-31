import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_bloc.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_state.dart';
import 'package:delivery_manager/features/places/presentation/screens/places_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

class _MockPlacesBloc extends MockBloc<PlacesEvent, PlacesState> implements PlacesBloc {}

/// "Restaurants & Stores" (home): the manager hides a place from customers or
/// shows it again, asked first, and chooses whether its owner is told (the
/// owner's ask, 2026-12-25).
void main() {
  late _MockPlacesBloc places;
  late StreamController<PlacesState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  const nour = Place(id: 9, name: 'Superette Nour', isStore: true, isHidden: true);
  const phare = Place(id: 4, name: 'Pizzeria Le Phare');
  const loaded = PlacesState(status: PlacesStatus.loaded, items: [nour, phare]);

  setUpAll(() => registerFallbackValue(const LoadPlacesEvent()));

  setUp(() {
    places = _MockPlacesBloc();
    states = StreamController<PlacesState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    PlacesState state = loaded,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
    RouteLog? routes,
  }) {
    whenListen(places, states.stream, initialState: state);
    return pumpPage(
      tester,
      const PlacesScreen(),
      locale: locale,
      themeMode: themeMode,
      settle: settle,
      blocs: [BlocProvider<PlacesBloc>.value(value: places)],
      routes: routes,
    );
  }

  /// The events the page added, oldest first (each read once).
  List<PlacesEvent> added() =>
      verify(() => places.add(captureAny())).captured.cast<PlacesEvent>();

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  Finder switchOf(Place place) => find.descendant(
    of: find.bySemanticsIdentifier('places.shown.${place.id}'),
    matching: find.byType(Switch),
  );

  Future<void> flip(WidgetTester tester, Place place) async {
    await tester.tap(switchOf(place));
    await tester.pumpAndSettle();
  }

  testWidgets('each place: its name, a store said as one, and whether '
      'customers see it', (tester) async {
    await pump(tester);

    expect(find.text(en.placesTitle), findsOneWidget);
    expect(find.text(en.placesHint), findsOneWidget);
    expect(find.text(en.storeNamed('Superette Nour')), findsOneWidget);
    expect(find.text('Pizzeria Le Phare'), findsOneWidget);
    expect(find.text(en.placeHidden), findsOneWidget);
    expect(find.text(en.placeShown), findsOneWidget);
    expect(tester.widget<Switch>(switchOf(nour)).value, isFalse);
    expect(tester.widget<Switch>(switchOf(phare)).value, isTrue);
  });

  // The owner's ask, 2026-12-30
  for (final (place, name, said, route) in [
    (phare, 'Pizzeria Le Phare', en.placeMenu, AppRoutes.placeMenu),
    (
      nour,
      en.storeNamed('Superette Nour'),
      en.orderProducts,
      AppRoutes.placeProducts,
    ),
  ]) {
    testWidgets('a tap on $name opens its ${said.toLowerCase()}', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);

      expect(find.text(said), findsOneWidget);
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();

      expect(routes.last.name, route);
      expect(routes.last.arguments, place);
      verifyNever(() => places.add(any()));
    });
  }

  testWidgets('back from a menu, no keyboard over the places found', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'phare');
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Pizzeria Le Phare'));
    await tester.pumpAndSettle();
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(
      tester.testTextInput.isVisible,
      isFalse,
      reason: 'the search took the focus back (seen on the emulator)',
    );
  });

  group('hiding a place', () {
    testWidgets('asks first, and nothing is sent before the answer', (tester) async {
      await pump(tester);

      await flip(tester, phare);

      expect(inDialog(find.text(en.hidePlaceQuestion('Pizzeria Le Phare'))), findsOneWidget);
      expect(inDialog(find.text(en.hidePlaceExplained)), findsOneWidget);
      expect(tester.widget<Switch>(switchOf(phare)).value, isTrue);
      verifyNever(() => places.add(any()));
    });

    testWidgets('without telling the owner: no message is asked', (tester) async {
      await pump(tester);
      await flip(tester, phare);

      expect(inDialog(find.text(en.placeOwnerMessage)), findsNothing);
      await tester.tap(inDialog(find.text(en.hidePlace)));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(added(), [const SetPlaceVisibilityEvent(id: 4, hidden: true)]);
    });

    testWidgets('telling the owner, with the manager\'s words', (tester) async {
      await pump(tester);
      await flip(tester, phare);

      await tester.tap(inDialog(find.text(en.tellPlaceOwner)));
      await tester.pumpAndSettle();
      // Read in its notification alone, where Android cuts a longer text
      expect(
        tester.widget<TextField>(inDialog(find.byType(TextField))).maxLength,
        300,
      );
      await tester.enterText(inDialog(find.byType(TextField)), 'Photos to redo');
      await tester.tap(inDialog(find.text(en.hidePlace)));
      await tester.pumpAndSettle();

      expect(added(), [
        const SetPlaceVisibilityEvent(id: 4, hidden: true, tellOwner: true, message: 'Photos to redo'),
      ]);
    });

    testWidgets('cancelled: nothing is sent', (tester) async {
      await pump(tester);
      await flip(tester, phare);

      await tester.tap(inDialog(find.text(en.cancel)));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      verifyNever(() => places.add(any()));
    });
  });

  testWidgets('a hidden store is shown again, its question says so', (tester) async {
    await pump(tester);
    await flip(tester, nour);
    final named = en.storeNamed('Superette Nour');

    expect(inDialog(find.text(en.showPlaceQuestion(named))), findsOneWidget);
    expect(inDialog(find.text(en.showPlaceExplained)), findsOneWidget);
    await tester.tap(inDialog(find.text(en.showPlace)));
    await tester.pumpAndSettle();

    expect(added(), [const SetPlaceVisibilityEvent(id: 9, hidden: false)]);
  });

  testWidgets('the place being sent waits: no switch to tap again', (tester) async {
    // A spinner turns: the page never settles
    await pump(tester, state: loaded.copyWith(busyId: 4), settle: false);

    expect(switchOf(phare), findsNothing);
    expect(switchOf(nour), findsOneWidget);
  });

  testWidgets('a change that failed says why, once', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    states.add(loaded.copyWith(actionFailure: 'Network connection error'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(fr.errorConnectionError), findsOneWidget);
    expect(added(), [const ClearPlacesFailureEvent()]);
    expect(find.text('Pizzeria Le Phare'), findsOneWidget);
  });

  group('the list', () {
    testWidgets('a name searched is asked once the typing stops', (tester) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), 'pi');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'pizza ');
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), [const LoadPlacesEvent(search: 'pizza')]);
    });

    testWidgets('a short page with more behind asks for the next one', (tester) async {
      await pump(tester, state: loaded.copyWith(lastPage: 2));

      expect(added(), [const LoadPlacesEvent(page: 2)]);
    });

    testWidgets('no place: says so', (tester) async {
      await pump(tester, state: const PlacesState(status: PlacesStatus.loaded));

      expect(find.text(en.noRestaurantsFound), findsOneWidget);
    });

    testWidgets('that cannot be read: says why, and tries again', (tester) async {
      await pump(
        tester,
        state: const PlacesState(status: PlacesStatus.error, errorMessage: 'Network connection error'),
      );

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [const LoadPlacesEvent()]);
    });
  });

  testWidgets('can be read in dark mode, and its question', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);

    await flip(tester, phare);
    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}, its question with '
        'the message too', (tester) async {
      await pump(tester, locale: locale);
      expect(tester.takeException(), isNull);

      await flip(tester, nour);
      await tester.tap(inDialog(find.byType(Switch)));
      await tester.pumpAndSettle();
      expect(inDialog(find.byType(TextField)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
