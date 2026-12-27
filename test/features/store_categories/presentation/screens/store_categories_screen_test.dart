import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_categories_screen.dart';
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

/// The manager's list of the shops' categories (the owner's ask, 2026-12-27):
/// in the order customers see them, dragged to another place, edited by a
/// tap, added by the +.
void main() {
  late MockStoreCategoriesBloc bloc;
  late StreamController<StoreCategoriesState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  final flour = StoreCategoryModel.fromJson(storeCategoryJson());
  final meat = StoreCategoryModel.fromJson(
    storeCategoryJson(
      id: 2,
      nameAr: 'اللحوم',
      nameFr: 'Viandes',
      nameEn: 'Meat',
      kindIds: [7, 8],
      productsCount: 0,
    ),
  );
  KindModel kind(int id, String name) => KindModel.fromJson(
    kindJson(
      id: id,
      nameAr: name,
      nameFr: name,
      nameEn: name,
      storeType: 'store',
    ),
  );
  final stores = kind(2, 'Stores');
  final kinds = [stores, kind(7, 'Butchers'), kind(8, 'Groceries')];
  final list = StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: [flour, meat],
    kinds: [stores],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockStoreCategoriesBloc();
    states = StreamController<StoreCategoriesState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    StoreCategoriesState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(bloc, states.stream, initialState: state ?? list);
    return pumpPage(
      tester,
      const StoreCategoriesScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<StoreCategoriesBloc>.value(value: bloc)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<StoreCategoriesEvent> added() => verify(
    () => bloc.add(captureAny()),
  ).captured.cast<StoreCategoriesEvent>();

  Future<void> dragFirstDown(WidgetTester tester) async {
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle).first),
    );
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
  }

  testWidgets('it opens on every category and its products; one kind of '
      'shops is not worth a word', (tester) async {
    await pump(tester);

    expect(added(), [const LoadStoreCategoriesEvent()]);
    expect(find.text(en.storeCategories), findsOneWidget);
    expect(find.text(en.storeCategoriesHint), findsOneWidget);
    expect(find.text('Flour & semolina'), findsOneWidget);
    expect(find.text('12 products in the catalog'), findsOneWidget);
    expect(find.text('Meat'), findsOneWidget);
    expect(find.text('No product in the catalog'), findsOneWidget);
    expect(find.text(en.allStores), findsNothing);
  });

  testWidgets('with several kinds of shops, a card says whose it is', (
    tester,
  ) async {
    await pump(tester, state: list.copyWith(kinds: kinds));

    expect(find.text(en.allStores), findsOneWidget);
    expect(find.text('Butchers · Groceries'), findsOneWidget);
  });

  testWidgets('its handle drags it to another place', (tester) async {
    await pump(tester);
    added();
    await dragFirstDown(tester);

    expect(added(), const [MoveStoreCategoryEvent(0, 1)]);
  });

  testWidgets('while a change is on its way, nothing else can change', (
    tester,
  ) async {
    final routes = RouteLog();
    await pump(tester, state: list.copyWith(isSaving: true), routes: routes);
    added();

    await dragFirstDown(tester);
    await tester.tap(find.text('Meat'));
    await tester.pumpAndSettle();

    verifyNever(() => bloc.add(any()));
    expect(routes.last.name, isNot(AppRoutes.storeCategory));
  });

  testWidgets('a tap opens its form, the + an empty one; the list is read '
      'again only when it changed', (tester) async {
    final routes = RouteLog();
    await pump(tester, state: list.copyWith(kinds: kinds), routes: routes);
    added();

    await tester.tap(find.text('Meat'));
    await tester.pumpAndSettle();
    expect(routes.last.name, AppRoutes.storeCategory);
    expect(routes.last.arguments, (category: meat, kinds: kinds));
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(routes.last.arguments, (category: null, kinds: kinds));
    navigatorKey.currentState!.pop(true);
    await tester.pumpAndSettle();
    expect(added(), [const LoadStoreCategoriesEvent()]);
  });

  testWidgets('a refusal is said, and the list stays', (tester) async {
    await pump(tester);

    states.add(list.copyWith(actionFailure: 'Open the page again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Open the page again'), findsOneWidget);
    expect(find.text('Meat'), findsOneWidget);
  });

  testWidgets('not read: why, and Retry reads again', (tester) async {
    await pump(
      tester,
      state: const StoreCategoriesState(
        status: StoreCategoriesStatus.error,
        errorMessage: 'Server down',
      ),
    );
    added();
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.text(en.retry));
    expect(added(), [const LoadStoreCategoriesEvent()]);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final (locale, name) in const [
    (Locale('fr'), 'Viandes'),
    (Locale('ar'), 'اللحوم'),
  ]) {
    testWidgets('fits a phone in ${locale.languageCode}, each category named '
        'in its language', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      final long = StoreCategoryModel.fromJson(
        storeCategoryJson(
          id: 3,
          nameAr: 'المعكرونة والأرز والبقوليات',
          nameFr: 'Pâtes, riz, légumes secs, etc.',
          productsCount: 1234,
        ),
      );
      await pump(
        tester,
        state: list.copyWith(categories: [meat, long], kinds: kinds),
        locale: locale,
      );

      expect(find.text(name), findsOneWidget);
      expect(find.text(long.nameIn(locale.languageCode)), findsOneWidget);
      expect(find.text(l10n.storeCategoriesHint), findsOneWidget);
      expect(find.text(l10n.productsInCatalog(0)), findsOneWidget);
      expect(find.text(l10n.allStores), findsOneWidget);
    });
  }
}
