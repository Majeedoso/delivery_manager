import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/review_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_check_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_checks_screen.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The checks made in the shops, read at the office (the owner's plan,
/// 2027-01-02): those that wait for a manager, the history of a product, what
/// was done in a shop; and the page of one, where a manager decides.
void main() {
  late MockCatalogReviewRepository repository;
  final en = lookupAppLocalizations(const Locale('en'));
  final flour = StoreCategoryModel.fromJson(storeCategoryJson());

  const semolina = CatalogProduct(
    id: 4,
    name: 'Semoule',
    size: '1 kg',
    unit: SaleUnit.piece,
    barcode: '6130012345678',
  );
  final opposed = CatalogCheck(
    id: 31,
    result: CheckResult.corrected,
    state: CheckState.waiting,
    isOpposed: true,
    barcode: '6130012345678',
    before: const {
      'name': 'Semoule fine',
      'brand': null,
      'weight_grams': null,
      'store_category_id': null,
      'image_url': null,
    },
    after: const {
      'name': 'Semoule extra fine',
      'brand': 'Amor Benamor',
      'weight_grams': 1000,
      'store_category_id': 1,
      'image_url': 'http://test.local/storage/catalog/new.jpg',
    },
    note: 'Nouveau paquet',
    by: 'Yacine Manager',
    checkedAt: DateTime(2026, 9, 30, 10, 12),
    shop: 'Superette Nour · Blida',
    product: semolina,
  );

  setUpAll(registerFallbacks);

  setUp(() => repository = MockCatalogReviewRepository());

  group('the list', () {
    late MockStoreCategoriesBloc shelves;
    final routes = RouteLog();

    void answers(
      Map<int, Either<Failure, Rows<CatalogCheck>>> pages, [
      ChecksQuery query = const ChecksQuery(state: CheckState.waiting),
    ]) {
      for (final MapEntry(key: page, value: answer) in pages.entries) {
        when(
          () => repository.getChecks(query, page),
        ).thenAnswer((_) async => answer);
      }
    }

    Future<void> pump(
      WidgetTester tester, {
      ChecksQuery query = const ChecksQuery(state: CheckState.waiting),
      String? of,
      Locale locale = const Locale('en'),
      ThemeMode themeMode = ThemeMode.light,
      StoreCategoriesState? categories,
      RouteFactory? onGenerateRoute,
    }) {
      shelves = MockStoreCategoriesBloc();
      whenListen(
        shelves,
        const Stream<StoreCategoriesState>.empty(),
        initialState:
            categories ??
            StoreCategoriesState(
              status: StoreCategoriesStatus.loaded,
              categories: [flour],
            ),
      );
      return pumpPage(
        tester,
        CatalogChecksScreen(query: query, of: of),
        locale: locale,
        themeMode: themeMode,
        routes: routes,
        onGenerateRoute: onGenerateRoute,
        blocs: [
          BlocProvider<PagedBloc<CatalogCheck>>(
            create: (_) =>
                PagedBloc((page) => repository.getChecks(query, page))
                  ..add(const LoadRowsEvent()),
          ),
          BlocProvider<StoreCategoriesBloc>.value(value: shelves),
        ],
      );
    }

    testWidgets('says each product, what was found, by whom, when and '
        'where', (tester) async {
      answers({
        1: Right(
          Rows([
            opposed,
            CatalogCheck(
              id: 32,
              result: CheckResult.added,
              state: CheckState.waiting,
              after: const {
                'name': 'Levure',
                'brand': 'Nouara',
                'size': '11 g',
              },
              checkedAt: DateTime(2026, 10, 1, 9),
            ),
            CatalogCheck(
              id: 33,
              result: CheckResult.toFinish,
              state: CheckState.waiting,
              barcode: '6134318001610',
              after: const {'barcode': '6134318001610'},
              checkedAt: DateTime(2026, 10, 1, 9),
            ),
          ]),
        ),
      });
      await pump(tester);

      expect(find.text(en.toReview), findsOneWidget);
      // As the catalog has it now
      expect(find.text('Semoule 1 kg'), findsOneWidget);
      expect(
        find.text('Corrected: Photo · Product name · Brand · Category · Weight'),
        findsOneWidget,
      );
      expect(find.text('Yacine Manager'), findsOneWidget);
      expect(find.text('Sep 30, 2026 10:12'), findsOneWidget);
      expect(find.text('Superette Nour · Blida'), findsOneWidget);
      // One that is not in the catalog yet, as the person wrote it
      expect(find.text('Levure Nouara 11 g'), findsOneWidget);
      expect(find.text(en.checkAdded), findsOneWidget);
      // One put aside with its barcode only
      expect(find.text(en.withoutName), findsOneWidget);
      expect(find.text(en.productToFinish), findsOneWidget);
    });

    testWidgets('shows the photo taken, else the one in the catalog', (
      tester,
    ) async {
      CatalogCheck check(int id, Map<String, dynamic> after) => CatalogCheck(
        id: id,
        result: CheckResult.corrected,
        state: CheckState.waiting,
        after: after,
        checkedAt: DateTime(2026, 9, 30),
        product: const CatalogProduct(
          id: 4,
          name: 'Semoule',
          unit: SaleUnit.piece,
          imageUrl: 'old.jpg',
        ),
      );
      answers({
        1: Right(
          Rows([
            check(31, const {'image_url': 'new.jpg'}),
            check(32, const {'name': 'Semoule fine'}),
          ]),
        ),
      });
      await pump(tester);

      expect(
        tester
            .widgetList<ProductPhoto>(find.byType(ProductPhoto))
            .map((photo) => photo.url),
        ['new.jpg', 'old.jpg'],
      );
    });

    testWidgets('a decision reads the list again; leaving without one does '
        'not', (tester) async {
      answers({
        1: Right(Rows([opposed])),
      });
      await pump(tester);

      await tester.tap(find.text('Semoule 1 kg'));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.catalogCheck);
      final given =
          routes.last.arguments
              as ({CatalogCheck check, List<StoreCategory> categories});
      expect(given.check, opposed);
      expect(given.categories, [flour]);
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      verify(
        () => repository.getChecks(
          const ChecksQuery(state: CheckState.waiting),
          1,
        ),
      ).called(1);

      await tester.tap(find.text('Semoule 1 kg'));
      await tester.pumpAndSettle();
      answers({1: const Right(Rows([]))});
      navigatorKey.currentState!.pop(true);
      await tester.pumpAndSettle();
      expect(find.text('Semoule 1 kg'), findsNothing);
      expect(find.text(en.nothingToReview), findsOneWidget);
    });

    for (final (query, title, empty) in [
      (
        const ChecksQuery(productId: 4),
        (AppLocalizations l10n) => l10n.productHistory,
        (AppLocalizations l10n) => l10n.noChecks,
      ),
      (
        const ChecksQuery(visit: 'v-1'),
        (AppLocalizations l10n) => l10n.checks,
        (AppLocalizations l10n) => l10n.noChecks,
      ),
    ]) {
      testWidgets('is the ${title(en)} of what it is asked for', (
        tester,
      ) async {
        answers({1: const Right(Rows([]))}, query);
        await pump(tester, query: query, of: 'Semoule 1 kg');

        expect(find.text(title(en)), findsOneWidget);
        expect(find.text('Semoule 1 kg'), findsOneWidget);
        expect(find.text(empty(en)), findsOneWidget);
      });
    }

    testWidgets('of what is decided says what became of each', (tester) async {
      const query = ChecksQuery(productId: 4);
      answers({
        1: Right(
          Rows([
            CatalogCheck(
              id: 30,
              result: CheckResult.corrected,
              state: CheckState.refused,
              after: const {'name': 'Farine'},
              checkedAt: DateTime(2026, 9, 29),
              product: semolina,
            ),
            opposed,
            CatalogCheck(
              id: 29,
              result: CheckResult.confirmed,
              after: const {'status': 'verified'},
              checkedAt: DateTime(2026, 9, 28),
              product: semolina,
            ),
          ]),
        ),
      }, query);
      await pump(tester, query: query);

      expect(find.text(en.checkRefused), findsOneWidget);
      expect(find.text(en.toReview), findsOneWidget);
      // One in the catalog needs no word
      expect(find.text(en.checkConfirmed), findsOneWidget);
    });

    testWidgets('a short page asks for the next one by itself', (
      tester,
    ) async {
      answers({
        1: Right(Rows([opposed], hasMore: true)),
        2: Right(
          Rows([
            CatalogCheck(
              id: 40,
              result: CheckResult.added,
              after: const {'name': 'Levure'},
              checkedAt: DateTime(2026, 9, 28),
            ),
          ]),
        ),
      });
      await pump(tester);

      expect(find.text('Semoule 1 kg'), findsOneWidget);
      expect(find.text('Levure'), findsOneWidget);
    });

    testWidgets('a next page not read says so once, and keeps the others', (
      tester,
    ) async {
      answers({
        1: Right(Rows([opposed], hasMore: true)),
        2: const Left(ServerFailure('Serveur indisponible')),
      });
      await pump(tester);

      expect(find.text('Semoule 1 kg'), findsOneWidget);
      expect(find.text('Serveur indisponible'), findsOneWidget);
    });

    testWidgets('not read: says why, with Retry', (tester) async {
      answers({1: const Left(ServerFailure('Serveur indisponible'))});
      await pump(tester);
      expect(find.text('Serveur indisponible'), findsOneWidget);

      answers({
        1: Right(Rows([opposed])),
      });
      await tester.tap(find.text(en.retry));
      await tester.pumpAndSettle();
      expect(find.text('Semoule 1 kg'), findsOneWidget);
    });

    testWidgets('the names of the categories not read: Retry too', (
      tester,
    ) async {
      answers({
        1: Right(Rows([opposed])),
      });
      await pump(
        tester,
        categories: const StoreCategoriesState(
          status: StoreCategoriesStatus.error,
          errorMessage: 'Serveur indisponible',
        ),
      );
      await tester.tap(find.text(en.retry));
      verify(() => shelves.add(const LoadStoreCategoriesEvent())).called(1);
    });

    for (final language in ['ar', 'fr', 'en']) {
      testWidgets('its words are whole in $language', (tester) async {
        answers({
          1: Right(Rows([opposed])),
        });
        await pump(tester, locale: Locale(language), of: 'Semoule 1 kg');

        expectWholeWords(tester);
        expectReadable(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('can be read in dark mode', (tester) async {
      answers({
        1: Right(Rows([opposed])),
      });
      await pump(tester, themeMode: ThemeMode.dark);
      expectReadable(tester);
    });
  });

  group('one check', () {
    Future<Future<Object?>> open(
      WidgetTester tester,
      CatalogCheck check, {
      Locale locale = const Locale('en'),
    }) => pumpOpener<Object?>(
      tester,
      (context) => Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => ReviewBloc(repository, id: check.id),
            child: CatalogCheckScreen(check: check, categories: [flour]),
          ),
        ),
      ),
      locale: locale,
    );

    void decides(Either<Failure, CatalogCheck> answer) => when(
      () => repository.decide(
        31,
        isTaken: any(named: 'isTaken'),
        fields: any(named: 'fields'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => answer);

    Finder field(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(CheckboxListTile),
    );

    Future<void> tap(WidgetTester tester, Finder what) async {
      await tester.ensureVisible(what);
      await tester.pumpAndSettle();
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    testWidgets('puts the catalog beside what the person wrote, and says why '
        'it waits', (tester) async {
      await open(tester, opposed);

      expect(find.text('Semoule 1 kg'), findsOneWidget);
      expect(find.text(en.checkCorrected), findsOneWidget);
      expect(find.text(en.changedMeanwhile), findsOneWidget);
      expect(find.text('Nouveau paquet'), findsOneWidget);
      // The catalog now, which is not what it was when the check was made
      expect(find.text(en.catalogSays('Semoule')), findsOneWidget);
      expect(find.text(en.checkSays('Semoule extra fine')), findsOneWidget);
      expect(find.text(en.checkSays('Amor Benamor')), findsOneWidget);
      expect(find.text(en.checkSays('1 kg')), findsOneWidget);
      expect(find.text(en.checkSays('Flour & semolina')), findsOneWidget);
      // Brand, weight and category: nothing yet
      expect(find.text(en.catalogSays('—')), findsNWidgets(3));
      expect(field(en.productPhoto), findsOneWidget);
    });

    testWidgets('accepted whole: says so, and tells the list', (tester) async {
      decides(
        Right(
          CatalogCheck(
            id: 31,
            result: CheckResult.corrected,
            checkedAt: DateTime(2026, 9, 30),
          ),
        ),
      );
      final closed = await open(tester, opposed);

      await tap(tester, find.text(en.accept));

      verify(
        () => repository.decide(31, isTaken: true, fields: null, note: ''),
      ).called(1);
      expect(find.byType(CatalogCheckScreen), findsNothing);
      expect(await closed, isTrue);
      expect(find.text(en.checkTaken), findsOneWidget);
    });

    testWidgets('only the fields ticked are taken, with a note', (
      tester,
    ) async {
      decides(Right(opposed));
      await open(tester, opposed);

      await tap(tester, field(en.productBrand));
      await tap(tester, field(en.productPhoto));
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), ' Photo floue ');
      await tap(tester, find.text(en.accept));

      verify(
        () => repository.decide(
          31,
          isTaken: true,
          fields: ['name', 'store_category_id', 'weight_grams'],
          note: 'Photo floue',
        ),
      ).called(1);
    });

    testWidgets('none ticked: nothing to accept', (tester) async {
      await open(tester, opposed);
      for (final name in [
        en.productPhoto,
        en.productName,
        en.productBrand,
        en.storeCategory,
        en.productWeight,
      ]) {
        await tap(tester, field(name));
      }

      final accept = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, en.accept),
      );
      expect(accept.onPressed, isNull);
    });

    testWidgets('refused: the catalog stays as it was', (tester) async {
      decides(
        Right(
          CatalogCheck(
            id: 31,
            result: CheckResult.corrected,
            state: CheckState.refused,
            checkedAt: DateTime(2026, 9, 30),
          ),
        ),
      );
      final closed = await open(tester, opposed);

      await tap(tester, find.text(en.reject));

      verify(
        () => repository.decide(31, isTaken: false, fields: null, note: ''),
      ).called(1);
      expect(find.byType(CatalogCheckScreen), findsNothing);
      expect(await closed, isTrue);
      expect(find.text(en.checkLeft), findsOneWidget);
    });

    testWidgets('someone else decided: says so, and tells the list', (
      tester,
    ) async {
      decides(
        const Left(
          ServerFailure(
            'This check has already been decided',
            errorCode: BaseCatalogReviewRepository.decidedAlready,
          ),
        ),
      );
      final closed = await open(tester, opposed);

      await tap(tester, find.text(en.accept));

      expect(find.byType(CatalogCheckScreen), findsNothing);
      expect(await closed, isTrue);
      expect(find.text('This check has already been decided'), findsOneWidget);
    });

    testWidgets('not sent: says why, and may be decided again', (
      tester,
    ) async {
      decides(const Left(ServerFailure('Another product has this barcode')));
      await open(tester, opposed);

      await tap(tester, find.text(en.accept));

      expect(find.text('Another product has this barcode'), findsOneWidget);
      expect(find.byType(CatalogCheckScreen), findsOneWidget);
      final accept = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, en.accept),
      );
      expect(accept.onPressed, isNotNull);
    });

    testWidgets('while it is sent, neither button can be tapped', (
      tester,
    ) async {
      final answer = Completer<Either<Failure, CatalogCheck>>();
      when(
        () => repository.decide(31, isTaken: true, fields: null, note: ''),
      ).thenAnswer((_) => answer.future);
      await open(tester, opposed);

      await tap(tester, find.text(en.accept));

      for (final button in [
        find.widgetWithText(FilledButton, en.accept),
        find.widgetWithText(TextButton, en.reject),
      ]) {
        expect(tester.widget<ButtonStyleButton>(button).onPressed, isNull);
      }
      answer.complete(Right(opposed));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogCheckScreen), findsNothing);
    });

    testWidgets('a product to take off the catalog says why, and may be '
        'accepted', (tester) async {
      decides(Right(opposed));
      await open(
        tester,
        CatalogCheck(
          id: 31,
          result: CheckResult.removed,
          state: CheckState.waiting,
          after: const {'status': 'removed', 'removal': 'not_sold'},
          checkedAt: DateTime(2026, 9, 30),
          product: semolina,
        ),
      );

      expect(
        find.text('${en.productRemoved}: ${en.removalNotSold}'),
        findsOneWidget,
      );
      expect(find.text(en.waitsForManager), findsOneWidget);
      await tap(tester, find.text(en.accept));
      verify(
        () => repository.decide(31, isTaken: true, fields: null, note: ''),
      ).called(1);
    });

    testWidgets('once decided, tells what it changed, who took it and what '
        'was left', (tester) async {
      await open(
        tester,
        CatalogCheck(
          id: 31,
          result: CheckResult.corrected,
          before: const {'name': 'Semoule fine', 'brand': null},
          after: const {'name': 'Semoule extra fine', 'brand': 'Amor'},
          taken: const ['name'],
          by: 'Yacine Manager',
          checkedAt: DateTime(2026, 9, 30, 10, 12),
          decidedBy: 'Karim Haddad',
          decidedAt: DateTime(2026, 9, 30, 18, 5),
          decisionNote: 'Marque à revoir',
          product: semolina,
        ),
      );

      expect(find.text('Semoule extra fine'), findsOneWidget);
      expect(find.text(en.valueBefore('Semoule fine')), findsOneWidget);
      expect(find.text(en.valueBefore('—')), findsNothing);
      expect(find.text(en.notTaken), findsOneWidget);
      expect(
        find.text(en.checkAcceptedBy('Karim Haddad', 'Sep 30, 2026 18:05')),
        findsOneWidget,
      );
      expect(find.text('Marque à revoir'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.text(en.accept), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('once refused, says by whom; one nobody decided on says '
        'nothing of it', (tester) async {
      await open(
        tester,
        CatalogCheck(
          id: 31,
          result: CheckResult.corrected,
          state: CheckState.refused,
          after: const {'name': 'Farine'},
          checkedAt: DateTime(2026, 9, 30),
          decidedBy: 'Karim Haddad',
          decidedAt: DateTime(2026, 9, 30, 18, 5),
          product: semolina,
        ),
      );
      expect(
        find.text(en.checkRefusedBy('Karim Haddad', 'Sep 30, 2026 18:05')),
        findsOneWidget,
      );
      // (nothing of a refused one was taken)
      expect(find.text(en.notTaken), findsNothing);
    });

    for (final language in ['ar', 'fr', 'en']) {
      testWidgets('its words are whole in $language', (tester) async {
        await open(tester, opposed, locale: Locale(language));
        expectWholeWords(tester);
        expectReadable(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
