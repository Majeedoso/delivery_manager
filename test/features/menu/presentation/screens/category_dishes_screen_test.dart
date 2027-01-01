import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/category_dishes_screen.dart';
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

/// The dishes of a category in the manager's hands (the owner's ask,
/// 2026-12-30): their price and time, whether they can be ordered, in the
/// order customers see them. The pencil edits the category itself.
void main() {
  late MockDishesBloc bloc;
  late StreamController<MenuListState<MenuItem>> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const pizzas = MenuCategory(id: 3, name: 'Pizzas', dishes: 2);
  const margherita = MenuItem(
    id: 21,
    categoryId: 3,
    name: 'Margherita',
    price: 450,
    preparationMinutes: 15,
  );
  const cheeses = MenuItem(
    id: 22,
    categoryId: 3,
    name: 'Four cheeses',
    price: 700,
    preparationMinutes: 20,
    isAvailable: false,
  );
  const dishes = MenuListState<MenuItem>(
    status: MenuListStatus.loaded,
    rows: [margherita, cheeses],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockDishesBloc();
    states = StreamController<MenuListState<MenuItem>>.broadcast();
  });

  tearDown(() => states.close());

  Widget page() => BlocProvider<DishesBloc>.value(
    value: bloc,
    child: const CategoryDishesScreen(restaurantId: 5, category: pizzas),
  );

  Future<void> pump(
    WidgetTester tester, {
    MenuListState<MenuItem> state = dishes,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(bloc, states.stream, initialState: state);
    return pumpPage(
      tester,
      page(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
    );
  }

  /// The events the page added, oldest first (each read once).
  List<MenuListEvent> added() => verify(
    () => bloc.add(captureAny()),
  ).captured.cast<MenuListEvent>();

  Finder switchOf(MenuItem dish) => find.descendant(
    of: find.bySemanticsIdentifier('menu.on.${dish.id}'),
    matching: find.byType(Switch),
  );

  testWidgets('it opens on the dishes, their price and what can be ordered', (
    tester,
  ) async {
    await pump(tester);

    expect(added(), [const LoadMenuListEvent()]);
    expect(find.text('Pizzas'), findsOneWidget);
    expect(find.text(en.menuOrderHint), findsOneWidget);
    expect(find.text('Margherita'), findsOneWidget);
    expect(find.text('450\u00A0DZD · 15\u00A0min'), findsOneWidget);
    expect(tester.widget<Switch>(switchOf(margherita)).value, isTrue);
    expect(find.text('700\u00A0DZD · 20\u00A0min'), findsOneWidget);
    expect(find.text(en.itemUnavailable), findsOneWidget);
    expect(tester.widget<Switch>(switchOf(cheeses)).value, isFalse);
  });

  // The owner's ask, 2027-01-01: an ingredient switched off stops its dishes
  testWidgets('one its restaurant is out of an ingredient of says which, its '
      'switch as it was', (tester) async {
    await pump(
      tester,
      state: dishes.copyWith(
        rows: const [
          MenuItem(
            id: 21,
            categoryId: 3,
            name: 'Margherita',
            price: 450,
            missingIngredients: ['Tomato', 'Basil'],
          ),
        ],
      ),
    );

    expect(find.text(en.dishMissing('Tomato, Basil')), findsOneWidget);
    expect(find.text(en.itemUnavailable), findsNothing);
    expect(tester.widget<Switch>(switchOf(margherita)).value, isTrue);
  });

  testWidgets('its handle drags a dish to another place, its switch takes it '
      'off sale', (tester) async {
    await pump(tester);
    added();

    await dragFirstRowDown(tester);
    expect(added(), const [MoveMenuRowEvent(0, 1)]);

    await tester.tap(switchOf(margherita));
    expect(added(), const [SwitchMenuRowEvent(21, false)]);
  });

  testWidgets('a tap opens its form, the + an empty one; each return reads '
      'the dishes again', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);
    added();

    for (final (door, dish) in [
      (find.text('Four cheeses'), cheeses),
      (find.byType(FloatingActionButton), null),
    ]) {
      await tester.tap(door);
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.dish);
      expect(routes.last.arguments, (
        restaurantId: 5,
        category: pizzas,
        dish: dish,
      ));

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadMenuListEvent()]);
    }
  });

  group('the pencil', () {
    /// Opens the category's form over the dishes, themselves over a page, and
    /// closes it with [result].
    Future<RouteLog> editCategory(WidgetTester tester, Object? result) async {
      final routes = RouteLog();
      whenListen(bloc, states.stream, initialState: dishes);
      await pumpOpener<void>(
        tester,
        (context) => Navigator.of(
          context,
        ).push<void>(MaterialPageRoute(builder: (_) => page())),
        routes: routes,
      );
      await tester.tap(find.byTooltip(en.editCategory));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.menuCategory);
      expect(routes.last.arguments, (restaurantId: 5, category: pizzas));

      navigatorKey.currentState!.pop(result);
      await tester.pumpAndSettle();
      return routes;
    }

    testWidgets('renames the category, for the next dish too', (tester) async {
      const renamed = MenuCategory(id: 3, name: 'Nos pizzas', dishes: 2);
      final routes = await editCategory(tester, (category: renamed));
      expect(find.text('Nos pizzas'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(routes.last.arguments, (
        restaurantId: 5,
        category: renamed,
        dish: null,
      ));
    });

    testWidgets('deletes it: its page closes too', (tester) async {
      await editCategory(tester, (category: null));

      expect(find.byType(CategoryDishesScreen), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('left without a change, nothing moves', (tester) async {
      await editCategory(tester, null);

      expect(find.byType(CategoryDishesScreen), findsOneWidget);
      expect(find.text('Pizzas'), findsOneWidget);
    });
  });

  testWidgets('a refusal is said, and the list stays', (tester) async {
    await pump(tester);

    states.add(dishes.copyWith(actionFailure: 'Open the page again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Open the page again'), findsOneWidget);
    expect(find.text('Margherita'), findsOneWidget);
  });

  testWidgets('a category without a dish says how to add one', (tester) async {
    await pump(tester, state: const MenuListState(status: MenuListStatus.loaded));

    expect(find.text(en.categoryEmpty), findsOneWidget);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final (locale, price) in const [
    (Locale('fr'), '12500\u00A0DZD · 120\u00A0min'),
    (Locale('ar'), '12500\u00A0دج · 120\u00A0د'),
  ]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(
        tester,
        state: dishes.copyWith(
          rows: const [
            MenuItem(
              id: 23,
              categoryId: 3,
              name: 'Méchoui d\'agneau pour dix personnes, avec sa semoule',
              price: 12500,
              preparationMinutes: 120,
              missingIngredients: ['Agneau', 'Semoule fine de la maison'],
            ),
            cheeses,
          ],
        ),
        locale: locale,
      );

      expect(find.text(price), findsOneWidget);
      expect(find.text(l10n.itemUnavailable), findsOneWidget);
      expect(
        find.text(l10n.dishMissing('Agneau, Semoule fine de la maison')),
        findsOneWidget,
      );
      expectWholeWords(tester);
    });
  }
}
