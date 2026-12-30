import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_products_screen.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tell_owner_button.dart';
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

/// A store's products in the manager's hands (the owner's ask, 2026-12-30):
/// their price and how each is sold, 10 at a time as the list is scrolled,
/// found by their name. The + adds one, a tap opens one.
void main() {
  late MockStoreProductsBloc bloc;
  late StreamController<StoreProductsState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const store = Place(
    id: 9,
    name: 'Superette Nour',
    isStore: true,
    kindId: 2,
  );
  const semolina = MenuItem(
    id: 51,
    categoryId: 31,
    name: 'Semoule fine',
    price: 60,
    portionGrams: 500,
  );
  const yeast = MenuItem(
    id: 52,
    categoryId: 31,
    name: 'Levure',
    price: 25,
    isAvailable: false,
  );

  StoreProductsState listOf(
    List<MenuItem> products, {
    String search = '',
    bool hasMore = false,
    bool isSaving = false,
    String? actionFailure,
  }) => StoreProductsState(
    query: ProductsQuery(restaurantId: 9, search: search),
    status: MenuListStatus.loaded,
    products: products,
    hasMore: hasMore,
    isSaving: isSaving,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockStoreProductsBloc();
    states = StreamController<StoreProductsState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    StoreProductsState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(
      bloc,
      states.stream,
      initialState: state ?? listOf([semolina, yeast]),
    );
    return pumpPage(
      tester,
      const StoreProductsScreen(place: store),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<StoreProductsBloc>.value(value: bloc)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<StoreProductsEvent> added() => verify(
    () => bloc.add(captureAny()),
  ).captured.cast<StoreProductsEvent>();

  Finder switchOf(MenuItem product) => find.descendant(
    of: find.bySemanticsIdentifier('menu.on.${product.id}'),
    matching: find.byType(Switch),
  );

  group('the list', () {
    testWidgets('it opens on the products, their price, how each is sold and '
        'what can be ordered', (tester) async {
      await pump(
        tester,
        state: listOf([
          semolina,
          yeast,
          const MenuItem(
            id: 53,
            categoryId: 31,
            name: 'Couscous',
            price: 240,
            portionGrams: 1000,
          ),
          const MenuItem(
            id: 54,
            categoryId: 31,
            name: 'Lentilles',
            price: 390,
            portionGrams: 1500,
          ),
        ]),
      );

      expect(added(), [const LoadProductsEvent()]);
      expect(find.text('Superette Nour'), findsOneWidget);
      expect(
        tester.widget<TellOwnerButton>(find.byType(TellOwnerButton)).placeId,
        9,
      );
      expect(find.text('Semoule fine'), findsOneWidget);
      for (final details in [
        '60\u00A0DZD · 500\u00A0g · 120\u00A0DZD\u00A0per\u00A0kg',
        '25\u00A0DZD · By\u00A0the\u00A0piece',
        // A kilogram: the price says it already
        '240\u00A0DZD · 1\u00A0kg',
        '390\u00A0DZD · 1.5\u00A0kg · 260\u00A0DZD\u00A0per\u00A0kg',
      ]) {
        expect(find.text(details), findsOneWidget, reason: details);
      }
      expect(tester.widget<Switch>(switchOf(semolina)).value, isTrue);
      expect(tester.widget<Switch>(switchOf(yeast)).value, isFalse);
      expect(find.text(en.itemUnavailable), findsOneWidget);
      expect(find.byIcon(Icons.drag_handle), findsNothing);
    });

    testWidgets('a switch takes a product off sale; nothing else changes '
        'until it is answered', (tester) async {
      await pump(tester);
      added();

      await tester.tap(switchOf(semolina));
      expect(added(), [const SwitchProductEvent(51, false)]);

      states.add(listOf([semolina, yeast], isSaving: true));
      await tester.pump();
      await tester.pump();
      expect(tester.widget<Switch>(switchOf(yeast)).onChanged, isNull);
    });

    testWidgets('words typed find the products, once typing stops', (
      tester,
    ) async {
      await pump(tester);
      added();

      await tester.enterText(find.byType(TextField), 's');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'sem ');
      await tester.pump(const Duration(milliseconds: 600));
      expect(added(), [const LoadProductsEvent('sem')]);

      // A space more is no other word
      states.add(listOf([semolina], search: 'sem'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'sem  ');
      await tester.pump(const Duration(milliseconds: 600));
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('a short page with more behind asks for the next one', (
      tester,
    ) async {
      await pump(tester, state: listOf([semolina], hasMore: true));

      expect(added(), [
        const LoadProductsEvent(),
        const LoadMoreProductsEvent(),
      ]);
    });

    testWidgets('the end of a long list asks for the next page once', (
      tester,
    ) async {
      final twenty = [
        for (var id = 1; id <= 20; id++)
          MenuItem(id: id, categoryId: 31, name: 'Produit $id', price: 60),
      ];
      await pump(tester, state: listOf(twenty, hasMore: true));
      expect(added(), [const LoadProductsEvent()]);

      for (var i = 0; i < 2; i++) {
        await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
        await tester.pumpAndSettle();
      }
      expect(added(), [const LoadMoreProductsEvent()]);
    });

    testWidgets('empty: says how to add the first one', (tester) async {
      await pump(tester, state: listOf([]));

      expect(find.text(en.noProductsYet), findsOneWidget);
    });

    testWidgets('nothing with these words: says so', (tester) async {
      await pump(tester, state: listOf([], search: 'Zz'));

      expect(find.text(en.noProductsFound), findsOneWidget);
      expect(find.text(en.noProductsYet), findsNothing);
    });

    testWidgets('that cannot be read: says why, and tries again with the '
        'same words', (tester) async {
      await pump(
        tester,
        state: const StoreProductsState(
          query: ProductsQuery(restaurantId: 9, search: 'sem'),
          status: MenuListStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      await tester.enterText(find.byType(TextField), 'sem');
      await tester.pump(const Duration(milliseconds: 600));
      added();

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [const LoadProductsEvent('sem')]);
    });

    testWidgets('a refusal is said, and the list stays', (tester) async {
      await pump(tester);

      states.add(
        listOf([semolina, yeast], actionFailure: 'Network connection error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(find.text('Semoule fine'), findsOneWidget);
    });
  });

  group('the form', () {
    testWidgets('+ opens an empty one; the products are read again after it, '
        'with the same words', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      await tester.enterText(find.byType(TextField), 'sem');
      await tester.pump(const Duration(milliseconds: 600));
      added();

      await tester.tap(find.byTooltip(en.addProduct));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.placeProduct);
      expect(routes.last.arguments, (place: store, product: null));

      // Left with the back button after one or more were saved
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadProductsEvent('sem')]);
      expect(
        tester.testTextInput.isVisible,
        isFalse,
        reason: 'the search took the focus back, its keyboard over the list',
      );
    });

    for (final (what, result, expected)
        in <(String, Object?, List<StoreProductsEvent>)>[
          (
            'saved, it changes in its place',
            (product: yeast.withAvailable(true)),
            [ProductChangedEvent(52, yeast.withAvailable(true))],
          ),
          (
            'deleted, it leaves the list',
            (product: null),
            const [ProductChangedEvent(52, null)],
          ),
          ('left as it was, nothing changes', null, const []),
        ]) {
      testWidgets('a tap opens a product; $what', (tester) async {
        final routes = RouteLog();
        await pump(tester, routes: routes);
        added();

        await tester.tap(find.text('Levure'));
        await tester.pumpAndSettle();
        expect(routes.last.name, AppRoutes.placeProduct);
        expect(routes.last.arguments, (place: store, product: yeast));

        navigatorKey.currentState!.pop(result);
        await tester.pumpAndSettle();
        if (expected.isEmpty) {
          verifyNever(() => bloc.add(any()));
        } else {
          expect(added(), expected);
        }
      });
    }
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final (locale, details) in const [
    (
      Locale('fr'),
      '99999\u00A0DZD · 12,5\u00A0kg · 7999\u00A0DZD\u00A0le\u00A0kg',
    ),
    (
      Locale('ar'),
      '99999\u00A0دج · 12.5\u00A0كغ · 7999\u00A0دج\u00A0للكيلوغرام',
    ),
  ]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(
        tester,
        state: listOf([
          const MenuItem(
            id: 55,
            categoryId: 31,
            name: 'Semoule de blé dur extra fine, le sac des grandes familles',
            price: 99999,
            portionGrams: 12500,
          ),
          yeast,
        ]),
        locale: locale,
      );

      expect(find.text(details), findsOneWidget);
      expect(find.text(l10n.itemUnavailable), findsOneWidget);
      expect(find.text(l10n.searchProducts), findsOneWidget);
    });
  }
}
