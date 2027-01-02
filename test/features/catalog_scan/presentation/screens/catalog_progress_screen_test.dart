import 'package:dartz/dartz.dart' show Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/progress_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_progress_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// How far the catalog is verified (the owner's plan, 2027-01-02): each number
/// opens the products, or the checks, that it counts.
void main() {
  late MockCatalogReviewRepository repository;
  late RouteLog routes;
  final en = lookupAppLocalizations(const Locale('en'));

  const progress = CatalogProgress(
    statuses: {
      ProductStatus.imported: 45031,
      ProductStatus.verified: 1312,
      ProductStatus.toFinish: 3,
      ProductStatus.removed: 2,
    },
    sources: [
      ProgressPart(
        source: 'stock',
        statuses: {
          ProductStatus.imported: 31000,
          ProductStatus.verified: 246,
          ProductStatus.toFinish: 0,
          ProductStatus.removed: 0,
        },
      ),
      ProgressPart(
        statuses: {
          ProductStatus.imported: 0,
          ProductStatus.verified: 17,
          ProductStatus.toFinish: 0,
          ProductStatus.removed: 0,
        },
      ),
    ],
    categories: [
      ProgressPart(
        id: 12,
        name: 'Soft drinks & juices',
        statuses: {
          ProductStatus.imported: 900,
          ProductStatus.verified: 88,
          ProductStatus.toFinish: 1,
          ProductStatus.removed: 0,
        },
      ),
      ProgressPart(
        statuses: {
          ProductStatus.imported: 39000,
          ProductStatus.verified: 4,
          ProductStatus.toFinish: 0,
          ProductStatus.removed: 0,
        },
      ),
    ],
    lacking: {
      ProductLack.photo: 120,
      ProductLack.brand: 8,
      ProductLack.size: 31,
    },
    withoutCategory: 5,
    results: {
      CheckResult.confirmed: 1100,
      CheckResult.corrected: 190,
      CheckResult.added: 24,
      CheckResult.toFinish: 6,
      CheckResult.removed: 7,
    },
    waiting: 9,
    places: [
      CheckedShop(place: 'Superette Nour', city: 'Blida', checks: 340),
      CheckedShop(place: 'Chez Amine', checks: 58),
    ],
  );

  setUp(() {
    repository = MockCatalogReviewRepository();
    routes = RouteLog();
    when(
      () => repository.getProgress(),
    ).thenAnswer((_) async => const Right(progress));
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpPage(
    tester,
    const CatalogProgressScreen(),
    locale: locale,
    themeMode: themeMode,
    routes: routes,
    blocs: [
      BlocProvider<ProgressBloc>(
        create: (_) =>
            ProgressBloc(repository)..add(const LoadProgressEvent()),
      ),
    ],
  );

  /// The row that says [label] with its [number]: a product and a check may
  /// be said "To finish" alike.
  Finder row(String label, String number) => find.byWidgetPredicate(
    (widget) =>
        widget is ListTile &&
        (widget.title! as Text).data == label &&
        (widget.trailing! as Text).data == number,
  );

  Future<void> tap(WidgetTester tester, Finder what) async {
    await scrollTo(tester, what);
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  testWidgets('says how many are verified, of those to verify', (tester) async {
    await pump(tester);

    // (one taken off is not work to do)
    expect(find.text('1,312 of 46,346 verified'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(1312 / 46346, 0.0001));
  });

  testWidgets('an empty catalog has no bar past its end', (tester) async {
    when(
      () => repository.getProgress(),
    ).thenAnswer((_) async => const Right(CatalogProgress()));
    await pump(tester);

    expect(find.text('0 of 0 verified'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0,
    );
    // Nothing is said of what does not exist
    expect(find.text(en.productSources), findsNothing);
    expect(find.text(en.stores), findsNothing);
    expect(find.text(en.toReview), findsNothing);
  });

  group('each number opens what it counts:', () {
    for (final (label, number, query) in [
      (en.productVerified, '1,312', const CatalogQuery()),
      (
        en.productNotVerified,
        '45,031',
        const CatalogQuery(status: ProductStatus.imported),
      ),
      (
        en.productToFinish,
        '3',
        const CatalogQuery(status: ProductStatus.toFinish),
      ),
      (
        en.productRemoved,
        '2',
        const CatalogQuery(status: ProductStatus.removed),
      ),
      (en.withoutPhoto, '120', const CatalogQuery(missing: ProductLack.photo)),
      (en.withoutBrand, '8', const CatalogQuery(missing: ProductLack.brand)),
      (en.withoutSize, '31', const CatalogQuery(missing: ProductLack.size)),
      (
        en.withoutCategory,
        '5',
        const CatalogQuery(categoryId: CatalogQuery.withoutCategory),
      ),
    ]) {
      testWidgets('the products, $label', (tester) async {
        await pump(tester);
        await tap(tester, row(label, number));
        expect(routes.last.name, AppRoutes.catalog);
        expect(routes.last.arguments, query);
      });
    }

    for (final (label, query) in [
      (
        '${en.productNotVerified}: 31,000',
        const CatalogQuery(status: ProductStatus.imported, source: 'stock'),
      ),
      ('${en.productVerified}: 246', const CatalogQuery(source: 'stock')),
      ('${en.productVerified}: 17', const CatalogQuery(source: 'none')),
      (
        '${en.productNotVerified}: 900',
        const CatalogQuery(status: ProductStatus.imported, categoryId: 12),
      ),
      (
        '${en.productToFinish}: 1',
        const CatalogQuery(status: ProductStatus.toFinish, categoryId: 12),
      ),
      (
        '${en.productVerified}: 4',
        const CatalogQuery(categoryId: CatalogQuery.withoutCategory),
      ),
    ]) {
      testWidgets('a source or a category, $label', (tester) async {
        await pump(tester);
        await tap(tester, find.text(label));
        expect(routes.last.name, AppRoutes.catalog);
        expect(routes.last.arguments, query);
      });
    }

    for (final (label, number, query, of) in [
      (en.toReview, '9', const ChecksQuery(state: CheckState.waiting), null),
      (
        en.resultConfirmed,
        '1,100',
        const ChecksQuery(result: CheckResult.confirmed),
        en.resultConfirmed,
      ),
      (
        en.resultCorrected,
        '190',
        const ChecksQuery(result: CheckResult.corrected),
        en.resultCorrected,
      ),
      (
        en.resultAdded,
        '24',
        const ChecksQuery(result: CheckResult.added),
        en.resultAdded,
      ),
      (
        en.productToFinish,
        '6',
        const ChecksQuery(result: CheckResult.toFinish),
        en.productToFinish,
      ),
      (
        en.productRemoved,
        '7',
        const ChecksQuery(result: CheckResult.removed),
        en.productRemoved,
      ),
      // (the sum of what was said)
      (en.allChecks, '1,327', const ChecksQuery(), null),
      (
        'Superette Nour · Blida',
        '340',
        const ChecksQuery(place: 'Superette Nour', city: 'Blida'),
        'Superette Nour · Blida',
      ),
      (
        'Chez Amine',
        '58',
        const ChecksQuery(place: 'Chez Amine'),
        'Chez Amine',
      ),
    ]) {
      testWidgets('the checks, $label', (tester) async {
        await pump(tester);
        await tap(tester, row(label, number));
        expect(routes.last.name, AppRoutes.catalogChecks);
        expect(routes.last.arguments, (query: query, of: of));
      });
    }

    testWidgets('a status without any product is no chip', (tester) async {
      await pump(tester);
      await scrollTo(tester, find.text('${en.productVerified}: 4'));
      // (two for the stock list, one typed by hand, three and two)
      expect(find.byType(ActionChip), findsNWidgets(8));
      expect(find.textContaining(': 0'), findsNothing);
    });
  });

  testWidgets('it is read again on the way back', (tester) async {
    await pump(tester);
    await tap(tester, row(en.toReview, '9'));
    when(() => repository.getProgress()).thenAnswer(
      (_) async => const Right(
        CatalogProgress(statuses: {ProductStatus.verified: 7}),
      ),
    );
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(row(en.productVerified, '7'), findsOneWidget);
  });

  testWidgets('not read: says why, with Retry; the last numbers stay when a '
      'later read fails', (tester) async {
    when(() => repository.getProgress()).thenAnswer(
      (_) async => const Left(ServerFailure('Serveur indisponible')),
    );
    await pump(tester);
    expect(find.text('Serveur indisponible'), findsOneWidget);

    when(
      () => repository.getProgress(),
    ).thenAnswer((_) async => const Right(progress));
    await tester.tap(find.text(en.retry));
    await tester.pumpAndSettle();
    expect(find.text('1,312 of 46,346 verified'), findsOneWidget);

    when(() => repository.getProgress()).thenAnswer(
      (_) async => const Left(ServerFailure('Serveur indisponible')),
    );
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('1,312 of 46,346 verified'), findsOneWidget);
    expect(find.text('Serveur indisponible'), findsOneWidget);
  });

  for (final (language, count) in [
    ('ar', '45,031'),
    ('fr', '45\u202f031'),
    ('en', '45,031'),
  ]) {
    testWidgets('its words are whole in $language, its numbers as written '
        'there', (tester) async {
      await pump(tester, locale: Locale(language));
      expect(find.text(count), findsOneWidget);
      for (var screen = 0; screen < 3; screen++) {
        expectWholeWords(tester);
        expectReadable(tester);
        expect(tester.takeException(), isNull);
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);
  });
}
