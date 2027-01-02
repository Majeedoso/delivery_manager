import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/catalog_visits_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The visits to the shops (the owner's plan, 2027-01-02): where, when, by
/// whom and what was done there; a tap opens the checks made.
void main() {
  late MockCatalogReviewRepository repository;
  final routes = RouteLog();
  final en = lookupAppLocalizations(const Locale('en'));

  final nour = PastVisit(
    visit: ShopVisit(
      uuid: 'v-1',
      place: 'Superette Nour',
      city: 'Blida',
      address: 'Rue des Frères Mokhtari',
      note: 'Rayon frais fermé',
      scanned: 34,
      startedAt: DateTime(2026, 9, 30, 10),
      finishedAt: DateTime(2026, 9, 30, 12, 30),
    ),
    summary: const VisitSummary(
      results: {
        CheckResult.confirmed: 20,
        CheckResult.corrected: 5,
        CheckResult.added: 0,
        CheckResult.toFinish: 2,
        CheckResult.removed: 0,
      },
    ),
    by: 'Yacine Manager',
  );

  setUpAll(registerFallbacks);

  setUp(() => repository = MockCatalogReviewRepository());

  void answers(Map<int, Either<Failure, Rows<PastVisit>>> pages) {
    for (final MapEntry(key: page, value: answer) in pages.entries) {
      when(() => repository.getVisits(page)).thenAnswer((_) async => answer);
    }
  }

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpPage(
    tester,
    const CatalogVisitsScreen(),
    locale: locale,
    themeMode: themeMode,
    routes: routes,
    blocs: [
      BlocProvider<PagedBloc<PastVisit>>(
        create: (_) =>
            PagedBloc(repository.getVisits)..add(const LoadRowsEvent()),
      ),
    ],
  );

  testWidgets('each says the shop, its day and hours, by whom, and what was '
      'done', (tester) async {
    answers({
      1: Right(Rows([nour])),
    });
    await pump(tester);

    expect(find.text('Superette Nour · Blida'), findsOneWidget);
    expect(find.text('Sep 30, 2026 10:00 – 12:30'), findsOneWidget);
    expect(find.text('Yacine Manager'), findsOneWidget);
    expect(find.text('Rue des Frères Mokhtari'), findsOneWidget);
    expect(find.text('Rayon frais fermé'), findsOneWidget);
    // Nothing is said of what was not done
    expect(
      find.text('Scanned: 34 · Right: 20 · Corrected: 5 · To finish: 2'),
      findsOneWidget,
    );
  });

  testWidgets('one that goes on says so; one that ends another day says '
      'which', (tester) async {
    answers({
      1: Right(
        Rows([
          PastVisit(
            visit: ShopVisit(
              uuid: 'v-2',
              place: 'Chez Amine',
              startedAt: DateTime(2026, 10, 1, 9),
            ),
            summary: const VisitSummary(),
          ),
          PastVisit(
            visit: ShopVisit(
              uuid: 'v-3',
              place: 'Le Marché',
              startedAt: DateTime(2026, 9, 29, 23),
              finishedAt: DateTime(2026, 9, 30, 0, 20),
            ),
            summary: const VisitSummary(),
          ),
        ]),
      ),
    });
    await pump(tester);

    expect(
      find.text('Oct 1, 2026 09:00 · ${en.visitGoesOn}'),
      findsOneWidget,
    );
    expect(
      find.text('Sep 29, 2026 23:00 – Sep 30, 2026 00:20'),
      findsOneWidget,
    );
    expect(find.text('Scanned: 0'), findsNWidgets(2));
  });

  testWidgets('a tap opens the checks made there', (tester) async {
    answers({
      1: Right(Rows([nour])),
    });
    await pump(tester);

    await tester.tap(find.text('Superette Nour · Blida'));
    await tester.pumpAndSettle();

    expect(routes.last.name, AppRoutes.catalogChecks);
    expect(routes.last.arguments, (
      query: const ChecksQuery(visit: 'v-1'),
      of: 'Superette Nour · Blida',
    ));
  });

  testWidgets('none yet; not read, with Retry; the next page by itself', (
    tester,
  ) async {
    answers({1: const Left(ServerFailure('Serveur indisponible'))});
    await pump(tester);
    expect(find.text('Serveur indisponible'), findsOneWidget);

    answers({1: const Right(Rows([]))});
    await tester.tap(find.text(en.retry));
    await tester.pumpAndSettle();
    expect(find.text(en.noVisits), findsOneWidget);

    answers({
      1: Right(Rows([nour], hasMore: true)),
      2: Right(
        Rows([
          PastVisit(
            visit: ShopVisit(
              uuid: 'v-2',
              place: 'Chez Amine',
              startedAt: DateTime(2026, 9, 1, 9),
            ),
            summary: const VisitSummary(),
          ),
        ]),
      ),
    });
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Superette Nour · Blida'), findsOneWidget);
    expect(find.text('Chez Amine'), findsOneWidget);
  });

  for (final language in ['ar', 'fr', 'en']) {
    testWidgets('its words are whole in $language', (tester) async {
      answers({
        1: Right(Rows([nour])),
      });
      await pump(tester, locale: Locale(language));

      expectWholeWords(tester);
      expectReadable(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    answers({
      1: Right(Rows([nour])),
    });
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);
  });
}
