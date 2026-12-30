import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// What the form is opened with.
typedef _Given = ({
  CatalogProduct? product,
  List<StoreCategory> categories,
  List<Kind> kinds,
  int? kindId,
});

/// The manager's Catalog page (the owner's ask, 2026-12-23): the products
/// every shop chooses from, 10 at a time as it is scrolled, found by a name
/// or a barcode, typed or scanned, a kind of shops and a category; a tap on
/// one edits it, the + adds one.
void main() {
  late MockCatalogBloc catalog;
  late StreamController<CatalogState> states;
  late MockStoreCategoriesBloc shelves;
  late StreamController<StoreCategoriesState> shelfStates;
  final en = lookupAppLocalizations(const Locale('en'));

  const semolina = CatalogProduct(
    id: 4,
    name: 'Semoule fine',
    unit: SaleUnit.kg,
    barcode: '6130012345676',
    storeCategoryId: 1,
  );

  final flour = StoreCategoryModel.fromJson(storeCategoryJson());
  final pasta = StoreCategoryModel.fromJson(
    storeCategoryJson(
      id: 14,
      nameAr: 'المعكرونة والأرز والبقوليات',
      nameFr: 'Pâtes, riz et légumes secs',
      nameEn: 'Pasta, rice & pulses',
    ),
  );
  final stores = KindModel.fromJson(
    kindJson(id: 2, nameEn: 'Stores', storeType: 'store'),
  );
  final butchers = KindModel.fromJson(
    kindJson(id: 7, nameEn: 'Butchers', storeType: 'store'),
  );
  final sorted = StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: [flour, pasta],
    kinds: [stores],
  );

  /// The same once the categories name kinds of shops.
  final meat = StoreCategoryModel.fromJson(
    storeCategoryJson(id: 5, nameEn: 'Meat', kindIds: [7]),
  );
  final byKind = StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: [
      StoreCategoryModel.fromJson(storeCategoryJson(kindIds: [2])),
      pasta,
      meat,
    ],
    kinds: [stores, butchers],
  );

  CatalogState listOf(
    List<CatalogProduct> products, {
    bool hasMore = false,
    String search = '',
    int? categoryId,
    int? kindId,
  }) => CatalogState(
    query: CatalogQuery(
      search: search,
      categoryId: categoryId,
      kindId: kindId,
    ),
    status: CatalogStatus.loaded,
    products: products,
    hasMore: hasMore,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    catalog = MockCatalogBloc();
    states = StreamController<CatalogState>.broadcast();
    shelves = MockStoreCategoriesBloc();
    shelfStates = StreamController<StoreCategoriesState>.broadcast();
  });

  tearDown(() {
    states.close();
    shelfStates.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    CatalogState? state,
    StoreCategoriesState? categories,
    bool settle = true,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(
      catalog,
      states.stream,
      initialState: state ?? listOf([semolina]),
    );
    whenListen(shelves, shelfStates.stream, initialState: categories ?? sorted);
    return pumpPage(
      tester,
      const CatalogScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      settle: settle,
      blocs: [
        BlocProvider<CatalogBloc>.value(value: catalog),
        BlocProvider<StoreCategoriesBloc>.value(value: shelves),
      ],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<CatalogEvent> added() =>
      verify(() => catalog.add(captureAny())).captured.cast<CatalogEvent>();

  group('the list', () {
    testWidgets('it opens on every product', (tester) async {
      await pump(tester);

      expect(added(), [const LoadCatalogEvent()]);
      expect(find.text(en.catalog), findsOneWidget);
    });

    testWidgets('a card: its name, its category, how it is sold and its barcode', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([
          semolina,
          const CatalogProduct(id: 9, name: 'Levure', unit: SaleUnit.piece),
        ]),
      );

      expect(find.text('Semoule fine'), findsOneWidget);
      expect(find.text(en.soldByWeight), findsOneWidget);
      expect(find.text(en.barcodeIs('6130012345676')), findsOneWidget);
      expect(find.text('Levure'), findsOneWidget);
      expect(find.text(en.soldByPiece), findsOneWidget);
      expect(find.textContaining('Barcode'), findsNWidgets(1));
      expect(find.text('Flour & semolina'), findsOneWidget);
      expect(find.text(en.withoutCategory), findsOneWidget);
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

      expect(added(), [const LoadCatalogEvent(CatalogQuery(search: 'sem'))]);
    });

    testWidgets('a short page with more behind asks for the next one', (
      tester,
    ) async {
      await pump(tester, state: listOf([semolina], hasMore: true));

      expect(added(), [
        const LoadCatalogEvent(),
        const LoadMoreCatalogEvent(),
      ]);
    });

    testWidgets('the end of a long list asks for the next page once', (
      tester,
    ) async {
      final twenty = [
        for (var id = 1; id <= 20; id++)
          CatalogProduct(id: id, name: 'Produit $id', unit: SaleUnit.piece),
      ];
      await pump(tester, state: listOf(twenty, hasMore: true));
      expect(added(), [const LoadCatalogEvent()]);

      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();

      expect(added(), [const LoadMoreCatalogEvent()]);
    });

    testWidgets('empty: says what the catalog is for', (tester) async {
      await pump(tester, state: listOf([]));

      expect(find.text(en.catalogEmpty), findsOneWidget);
      expect(find.text(en.catalogEmptyHint), findsOneWidget);
    });

    testWidgets('nothing with these words: says so', (tester) async {
      await pump(tester, state: listOf([], search: 'Zz'));

      expect(find.text(en.noProductsFound), findsOneWidget);
      expect(find.text(en.catalogEmpty), findsNothing);
    });

    testWidgets('that cannot be read: says why, and tries again', (
      tester,
    ) async {
      await pump(
        tester,
        state: const CatalogState(
          status: CatalogStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      added();

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [const LoadCatalogEvent()]);
    });

    testWidgets('a next page that failed is said once, and the list stays', (
      tester,
    ) async {
      await pump(tester);
      added();

      states.add(
        listOf([semolina]).copyWith(actionFailure: 'Network connection error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(find.text('Semoule fine'), findsOneWidget);
      expect(added(), [const ClearCatalogFailureEvent()]);
    });
  });

  group('the form', () {
    testWidgets('+ opens an empty one, and the product saved is shown', (
      tester,
    ) async {
      final routes = RouteLog();
      await pump(
        tester,
        routes: routes,
        categories: byKind,
        state: listOf([semolina], kindId: 7),
      );
      added();

      await tester.tap(find.byTooltip(en.addProduct));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.catalogProduct);
      final given = routes.last.arguments! as _Given;
      expect(
        [given.product, given.categories, given.kinds, given.kindId],
        [null, byKind.categories, byKind.kinds, 7],
      );

      const saved = CatalogProduct(id: 9, name: 'Levure', unit: SaleUnit.piece);
      navigatorKey.currentState!.pop(saved);
      await tester.pumpAndSettle();
      expect(added(), [const CatalogProductSavedEvent(saved)]);
    });

    testWidgets('a tap on a product opens it; left as it was, nothing '
        'changes', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      added();

      await tester.tap(find.text('Semoule fine'));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.catalogProduct);
      final given = routes.last.arguments! as _Given;
      expect(
        [given.product, given.categories, given.kinds, given.kindId],
        [semolina, sorted.categories, isEmpty, null],
      );

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      verifyNever(() => catalog.add(any()));
    });
  });

  group('the filters', () {
    Finder filter(String name) =>
        find.bySemanticsIdentifier('catalog.filter.$name');

    Future<void> choose(WidgetTester tester, String name, String choice) async {
      await tester.tap(filter(name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(choice).last);
      await tester.pumpAndSettle();
    }

    testWidgets('one category, or the products without one, with the words '
        'typed', (tester) async {
      await pump(tester, state: listOf([semolina], search: 'sem'));
      await tester.enterText(find.byType(TextField), 'sem');
      await tester.pump(const Duration(milliseconds: 600));
      added();

      await choose(tester, 'category', 'Pasta, rice & pulses');
      await choose(tester, 'category', en.withoutCategory);

      expect(added(), const [
        LoadCatalogEvent(CatalogQuery(search: 'sem', categoryId: 14)),
        LoadCatalogEvent(
          CatalogQuery(
            search: 'sem',
            categoryId: CatalogQuery.withoutCategory,
          ),
        ),
      ]);
    });

    testWidgets('the kind of shops first, once a category names one', (
      tester,
    ) async {
      await pump(tester);
      expect(filter('kind'), findsNothing);

      shelfStates.add(byKind);
      await tester.pumpAndSettle();
      added();
      expect(
        tester.getTopLeft(filter('kind')).dy,
        lessThan(tester.getTopLeft(filter('category')).dy),
      );
      await choose(tester, 'kind', 'Butchers');

      expect(added(), const [LoadCatalogEvent(CatalogQuery(kindId: 7))]);
    });

    testWidgets('a kind offers its categories and those of all shops', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([], kindId: 7),
        categories: byKind,
      );
      await tester.tap(filter('category'));
      await tester.pumpAndSettle();

      expect(find.text('Meat'), findsOneWidget);
      expect(find.text('Pasta, rice & pulses'), findsOneWidget);
      expect(find.text('Flour & semolina'), findsNothing);
      expect(find.text(en.withoutCategory), findsNothing);
    });

    for (final (what, category, kept) in [
      ('one it has stays', 5, 5),
      ('one of all shops stays', 14, 14),
      ('one it does not have goes', 1, null),
      (
        'the products without one go',
        CatalogQuery.withoutCategory,
        null,
      ),
    ]) {
      testWidgets('another kind chosen, the category: $what', (tester) async {
        await pump(
          tester,
          state: listOf([semolina], categoryId: category),
          categories: byKind,
        );
        added();
        await choose(tester, 'kind', 'Butchers');

        expect(added(), [
          LoadCatalogEvent(CatalogQuery(categoryId: kept, kindId: 7)),
        ]);
      });
    }

    testWidgets('no category names the kind chosen any more: every product '
        'again', (tester) async {
      await pump(
        tester,
        state: listOf([semolina], kindId: 7),
        categories: byKind,
      );
      added();

      shelfStates.add(byKind.copyWith(categories: [flour, pasta]));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(added(), const [LoadCatalogEvent()]);
    });

    testWidgets('a barcode scanned is looked for at once, once', (
      tester,
    ) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('delivery/barcode'),
        (_) async => '6130012345676',
      );
      await pump(tester);
      added();
      await tester.enterText(find.byType(TextField), 'sem');
      await tester.tap(find.byTooltip(en.scanBarcode));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), const [
        LoadCatalogEvent(CatalogQuery(search: '6130012345676')),
      ]);
    });

    testWidgets('stay when other words are typed, and at a pull', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([semolina], categoryId: 5, kindId: 7),
        categories: byKind,
      );
      expect(find.text('Butchers'), findsOneWidget);
      added();

      await tester.enterText(find.byType(TextField), 'ri');
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), const [
        LoadCatalogEvent(CatalogQuery(search: 'ri', categoryId: 5, kindId: 7)),
      ]);
    });

    testWidgets('nothing in a category: says so, not that the catalog is '
        'empty', (tester) async {
      await pump(tester, state: listOf([], categoryId: 14));

      expect(find.text(en.noProductsFound), findsOneWidget);
      expect(find.text(en.catalogEmpty), findsNothing);
    });

    testWidgets('the category chosen was deleted meanwhile: every product '
        'again', (tester) async {
      await pump(tester, state: listOf([semolina], categoryId: 14));
      added();

      shelfStates.add(sorted.copyWith(categories: [flour]));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(added(), const [LoadCatalogEvent()]);
    });
  });

  group('the categories', () {
    testWidgets('are read with the products, and again on the way back from '
        'their page', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      verify(() => shelves.add(const LoadStoreCategoriesEvent())).called(1);

      await tester.tap(find.byTooltip(en.storeCategories));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.storeCategories);
      verifyNever(() => shelves.add(any()));

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      verify(() => shelves.add(const LoadStoreCategoriesEvent())).called(1);
    });

    testWidgets('not there yet: no product can be added', (tester) async {
      await pump(
        tester,
        categories: const StoreCategoriesState(),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('not read: why, and Retry reads them again', (tester) async {
      await pump(
        tester,
        categories: const StoreCategoriesState(
          status: StoreCategoriesStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      verify(() => shelves.add(any())).called(1);

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      verify(() => shelves.add(const LoadStoreCategoriesEvent())).called(1);
    });
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}, the longest names '
        'too', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(
        tester,
        locale: locale,
        categories: byKind,
        state: listOf(categoryId: 14, kindId: 7, [
          const CatalogProduct(
            id: 4,
            name:
                'Semoule de blé dur extra fine pour pâtisserie orientale, sac '
                'de 5 kg',
            unit: SaleUnit.kg,
            barcode: '16130012345673',
            storeCategoryId: 14,
          ),
        ]),
      );
      final barcode = find.text(l10n.barcodeIs('16130012345673'));
      expect(barcode, findsOneWidget);
      // On the card and in the filter
      expect(find.text(pasta.nameIn(locale.languageCode)), findsNWidgets(2));
      expect(
        tester.getSize(barcode).height,
        lessThan(1.5 * tester.getSize(find.text(l10n.soldByWeight)).height),
        reason: 'the digits stay on one line, to be read against the product\'s',
      );

      states.add(listOf([]));
      await tester.pumpAndSettle();
      expect(find.text(l10n.allCategories), findsOneWidget);
      expect(find.text(l10n.allKinds), findsOneWidget);
      expect(find.text(l10n.catalogEmptyHint), findsOneWidget);
    });
  }
}
