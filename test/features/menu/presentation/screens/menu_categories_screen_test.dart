import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_categories_screen.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';
import '../../drag.dart';

/// A restaurant's menu in the manager's hands (the owner's ask, 2026-12-30):
/// its categories in the order customers see them, dragged to another place,
/// shown or hidden by their switch, opened on their dishes by a tap.
void main() {
  late MockMenuCategoriesBloc bloc;
  late StreamController<MenuListState<MenuCategory>> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const roma = Place(id: 5, name: 'Pizza Roma');
  const pizzas = MenuCategory(
    id: 3,
    name: 'Pizzas',
    dishes: 12,
    availableDishes: 10,
  );
  const drinks = MenuCategory(id: 4, name: 'Drinks', isShown: false);
  const menu = MenuListState<MenuCategory>(
    status: MenuListStatus.loaded,
    rows: [pizzas, drinks],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockMenuCategoriesBloc();
    states = StreamController<MenuListState<MenuCategory>>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    MenuListState<MenuCategory> state = menu,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
    Place place = roma,
  }) {
    whenListen(bloc, states.stream, initialState: state);
    return pumpPage(
      tester,
      MenuCategoriesScreen(place: place),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<MenuCategoriesBloc>.value(value: bloc)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<MenuListEvent> added() => verify(
    () => bloc.add(captureAny()),
  ).captured.cast<MenuListEvent>();

  Finder switchOf(MenuCategory category) => find.descendant(
    of: find.bySemanticsIdentifier('menu.on.${category.id}'),
    matching: find.byType(Switch),
  );

  testWidgets('it opens on the categories, their dishes and what customers '
      'see', (tester) async {
    await pump(tester);

    expect(added(), [const LoadMenuListEvent()]);
    expect(find.text('Pizza Roma'), findsOneWidget);
    expect(find.text(en.menuOrderHint), findsOneWidget);
    expect(find.text('Pizzas'), findsOneWidget);
    expect(find.text('12 dishes, 10 available'), findsOneWidget);
    expect(tester.widget<Switch>(switchOf(pizzas)).value, isTrue);
    expect(find.bySemanticsLabel(en.categoryShown), findsNWidgets(2));
    expect(find.text('Drinks'), findsOneWidget);
    expect(find.text('No dish yet'), findsOneWidget);
    expect(find.text(en.categoryHidden), findsOneWidget);
    expect(tester.widget<Switch>(switchOf(drinks)).value, isFalse);
  });

  testWidgets('its handle drags a category to another place, its switch '
      'hides it', (tester) async {
    await pump(tester);
    added();

    await dragFirstRowDown(tester);
    expect(added(), const [MoveMenuRowEvent(0, 1)]);

    await tester.tap(switchOf(pizzas));
    expect(added(), const [SwitchMenuRowEvent(3, false)]);
    await tester.tap(switchOf(drinks));
    expect(added(), const [SwitchMenuRowEvent(4, true)]);
  });

  testWidgets('while a change is on its way, nothing else can change', (
    tester,
  ) async {
    final routes = RouteLog();
    await pump(tester, state: menu.copyWith(isSaving: true), routes: routes);
    added();

    await dragFirstRowDown(tester);
    await tester.tap(switchOf(pizzas));
    await tester.tap(find.text('Pizzas'));
    await tester.pumpAndSettle();

    verifyNever(() => bloc.add(any()));
    expect(routes.last.name, isNot(AppRoutes.categoryDishes));
  });

  testWidgets('a tap opens its dishes, the + an empty form, the two icons the '
      "restaurant's options and its ingredients; each return reads the list "
      'again', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);
    added();

    for (final (door, route, arguments) in [
      (
        find.text('Drinks'),
        AppRoutes.categoryDishes,
        (restaurantId: 5, category: drinks),
      ),
      (
        find.byType(FloatingActionButton),
        AppRoutes.menuCategory,
        (restaurantId: 5, category: null),
      ),
      (find.byTooltip(en.menuOptions), AppRoutes.menuOptions, 5),
      (find.byTooltip(en.ingredients), AppRoutes.menuIngredients, 5),
    ]) {
      await tester.tap(door);
      await tester.pumpAndSettle();
      expect(routes.last.name, route);
      expect(routes.last.arguments, arguments);

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadMenuListEvent()], reason: route);
    }
  });

  testWidgets("its owner can be told, on this restaurant's name", (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byTooltip(en.tellPlaceOwner));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(en.ownerMessage), findsOneWidget);
  });

  testWidgets('a long name stays large enough to read beside the icons', (
    tester,
  ) async {
    const name = 'Restaurant Le Grand Bleu de Sidi Fredj, côté port';
    await pump(tester, place: const Place(id: 5, name: name));

    expect(tester.getRect(find.text(name)).height, greaterThan(12));
  });

  testWidgets('a refusal is said, and the list stays', (tester) async {
    await pump(tester);

    states.add(menu.copyWith(actionFailure: 'Open the page again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Open the page again'), findsOneWidget);
    expect(find.text('Drinks'), findsOneWidget);
  });

  testWidgets('not read: why, and Retry reads again', (tester) async {
    await pump(
      tester,
      state: const MenuListState(
        status: MenuListStatus.error,
        errorMessage: 'Server down',
      ),
    );
    added();
    expect(find.text('Server down'), findsOneWidget);

    await tester.tap(find.text(en.retry));
    expect(added(), [const LoadMenuListEvent()]);
  });

  testWidgets('a menu without a category says how to add one', (tester) async {
    await pump(
      tester,
      state: const MenuListState(status: MenuListStatus.loaded),
    );

    expect(find.text(en.menuEmpty), findsOneWidget);
    expect(find.text(en.menuOrderHint), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(
        tester,
        state: menu.copyWith(
          rows: const [
            MenuCategory(
              id: 7,
              name: 'Sandwichs, burgers et tacos de la maison',
              dishes: 112,
              availableDishes: 104,
            ),
            drinks,
          ],
        ),
        locale: locale,
      );

      expect(find.text(l10n.menuOrderHint), findsOneWidget);
      expect(find.text(l10n.categoryDishes(112, 104)), findsOneWidget);
      expect(find.text(l10n.categoryHidden), findsOneWidget);
    });
  }
}
