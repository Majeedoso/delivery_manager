import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The manager's Catalog page (the owner's ask, 2026-12-23): the products
/// every shop chooses from, 10 at a time as it is scrolled, found by a name
/// or a barcode; a tap on one edits it, the + adds one.
void main() {
  late MockCatalogBloc catalog;
  late StreamController<CatalogState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const semolina = CatalogProduct(
    id: 4,
    name: 'Semoule fine',
    unit: SaleUnit.kg,
    barcode: '6130012345676',
  );

  CatalogState listOf(
    List<CatalogProduct> products, {
    bool hasMore = false,
    String search = '',
  }) => CatalogState(
    query: CatalogQuery(search: search),
    status: CatalogStatus.loaded,
    products: products,
    hasMore: hasMore,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    catalog = MockCatalogBloc();
    states = StreamController<CatalogState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    CatalogState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(
      catalog,
      states.stream,
      initialState: state ?? listOf([semolina]),
    );
    return pumpPage(
      tester,
      const CatalogScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<CatalogBloc>.value(value: catalog)],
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

    testWidgets('a card: its name, how it is sold and its barcode', (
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

      expect(added(), [const LoadCatalogEvent('sem')]);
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
      await pump(tester, routes: routes);
      added();

      await tester.tap(find.byTooltip(en.addProduct));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.catalogProduct);
      expect(routes.last.arguments, isNull);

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
      expect(routes.last.arguments, semolina);

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      verifyNever(() => catalog.add(any()));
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
        state: listOf([
          const CatalogProduct(
            id: 4,
            name:
                'Semoule de blé dur extra fine pour pâtisserie orientale, sac '
                'de 5 kg',
            unit: SaleUnit.kg,
            barcode: '16130012345673',
          ),
        ]),
      );
      final barcode = find.text(l10n.barcodeIs('16130012345673'));
      expect(barcode, findsOneWidget);
      expect(
        tester.getSize(barcode).height,
        lessThan(1.5 * tester.getSize(find.text(l10n.soldByWeight)).height),
        reason: 'the digits stay on one line, to be read against the product\'s',
      );

      states.add(listOf([]));
      await tester.pumpAndSettle();
      expect(find.text(l10n.catalogEmptyHint), findsOneWidget);
    });
  }
}
