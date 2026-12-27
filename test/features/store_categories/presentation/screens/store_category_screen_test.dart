import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/features/store_categories/presentation/screens/store_category_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The form that adds a category of the shops' products, edits one or deletes
/// it (the owner's ask, 2026-12-27): its name in the three languages and the
/// kinds of shops that see it first.
void main() {
  late MockStoreCategoriesBloc bloc;
  late StreamController<StoreCategoriesState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  final meat = StoreCategoryModel.fromJson(
    storeCategoryJson(
      id: 2,
      nameAr: 'اللحوم',
      nameFr: 'Viandes',
      nameEn: 'Meat',
      kindIds: [7],
    ),
  );
  final kinds = [
    for (final (id, ar, fr, name) in const [
      (2, 'المتاجر', 'Magasins', 'Stores'),
      (7, 'الجزارون', 'Boucheries', 'Butchers'),
      (8, 'محلات المواد الغذائية والخضر', 'Alimentation, fruits, légumes', 'Food'),
    ])
      KindModel.fromJson(
        kindJson(
          id: id,
          nameAr: ar,
          nameFr: fr,
          nameEn: name,
          storeType: 'store',
        ),
      ),
  ];

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockStoreCategoriesBloc();
    states = StreamController<StoreCategoriesState>.broadcast();
    whenListen(bloc, states.stream, initialState: const StoreCategoriesState());
  });

  tearDown(() => states.close());

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    StoreCategory? category,
    List<Kind>? of,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpOpener<Object?>(
    tester,
    (context) => Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<StoreCategoriesBloc>.value(
          value: bloc,
          child: StoreCategoryScreen(category: category, kinds: of ?? kinds),
        ),
      ),
    ),
    locale: locale,
    themeMode: themeMode,
  );

  Finder name(String language) =>
      find.byKey(ValueKey('storeCategory.name.$language'));

  Future<void> tap(WidgetTester tester, Finder control) async {
    await tester.ensureVisible(control);
    await tester.pumpAndSettle();
    await tester.tap(control);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  Future<void> tapKind(WidgetTester tester, String name) =>
      tap(tester, find.widgetWithText(FilterChip, name));

  /// What the form sent.
  StoreCategoriesEvent sent() =>
      verify(() => bloc.add(captureAny())).captured.single
          as StoreCategoriesEvent;

  Future<void> writeNames(WidgetTester tester) async {
    await tester.enterText(name('ar'), ' الخبز ');
    await tester.enterText(name('fr'), 'Pain');
    await tester.enterText(name('en'), 'Bread');
  }

  testWidgets('a new one: three names, and it is every shop\'s until a kind '
      'is ticked', (tester) async {
    await open(tester);
    expect(find.text(en.addCategory), findsOneWidget);
    expect(find.text(en.deleteCategory), findsNothing);

    await writeNames(tester);
    await tapText(tester, en.save);
    expect(
      sent(),
      const SaveStoreCategoryEvent(
        StoreCategoryDraft(nameAr: 'الخبز', nameFr: 'Pain', nameEn: 'Bread'),
      ),
    );

    await tapKind(tester, 'Food');
    await tapKind(tester, 'Stores');
    await tapText(tester, en.save);
    expect((sent() as SaveStoreCategoryEvent).draft.kindIds, [2, 8]);
  });

  testWidgets('with a single kind of shops there is nothing to tick, and what '
      'was ticked before is kept', (tester) async {
    await open(tester, category: meat, of: [kinds.first]);
    expect(find.text(en.whichStoresFirst), findsNothing);
    expect(find.byType(FilterChip), findsNothing);

    await tapText(tester, en.save);
    expect((sent() as SaveStoreCategoryEvent).draft.kindIds, [7]);
  });

  testWidgets('a name missing: nothing is sent, and it says so', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(name('fr'), 'Pain');
    await tester.enterText(name('en'), '  ');
    await tapText(tester, en.save);

    expect(find.text(en.kindNameRequired), findsNWidgets(2));
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('one opens filled in, and is saved under its own id', (
    tester,
  ) async {
    await open(tester, category: meat);
    expect(find.text(en.editCategory), findsOneWidget);
    expect(find.text('اللحوم'), findsOneWidget);
    expect(find.text('Viandes'), findsOneWidget);

    await tester.enterText(name('en'), 'x' * 40);
    await tapKind(tester, 'Butchers');
    await tapText(tester, en.save);

    expect(
      sent(),
      SaveStoreCategoryEvent(
        StoreCategoryDraft(
          id: 2,
          nameAr: 'اللحوم',
          nameFr: 'Viandes',
          nameEn: 'x' * 30,
        ),
      ),
    );
  });

  testWidgets('it is deleted once the question is answered', (tester) async {
    await open(tester, category: meat);
    await tapText(tester, en.deleteCategory);
    expect(find.text(en.deleteCategoryQuestion('Meat')), findsOneWidget);
    await tapText(tester, en.cancel);
    verifyNever(() => bloc.add(any()));

    await tapText(tester, en.deleteCategory);
    await tapText(tester, en.delete);
    expect(sent(), const DeleteStoreCategoryEvent(2));
  });

  group('the answer', () {
    testWidgets('while it is sent, nothing can be tapped', (tester) async {
      await open(tester, category: meat);
      states.add(const StoreCategoriesState(isSaving: true));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.save), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => bloc.add(any()));
    });

    for (final (what, left, said) in [
      ('saved', [meat], en.categorySaved),
      ('deleted', <StoreCategory>[], en.categoryDeleted),
    ]) {
      testWidgets('$what, the form closes and says so', (tester) async {
        final closed = await open(tester, category: meat);
        states.add(StoreCategoriesState(categories: left, saved: true));
        await tester.pumpAndSettle();

        expect(await closed, isTrue);
        expect(find.byType(StoreCategoryScreen), findsNothing);
        expect(find.text(said), findsOneWidget);
      });
    }

    testWidgets('refused, it stays with what was typed and says why', (
      tester,
    ) async {
      await open(tester);
      await writeNames(tester);
      states.add(const StoreCategoriesState(actionFailure: 'Encore utilisée'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Encore utilisée'), findsOneWidget);
      expect(find.text('Bread'), findsOneWidget);
    });
  });

  group('leaving', () {
    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('untouched, or put back as it was, it closes at once', (
      tester,
    ) async {
      final closed = await open(tester, category: meat);
      await tapKind(tester, 'Food');
      await tapKind(tester, 'Food');
      await goBack(tester);

      expect(await closed, isNull);
      expect(find.byType(StoreCategoryScreen), findsNothing);
    });

    testWidgets('with a kind changed, it asks first', (tester) async {
      final closed = await open(tester, category: meat);
      await tapKind(tester, 'Butchers');
      await goBack(tester);
      expect(find.text(en.unsavedChanges), findsOneWidget);

      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, category: meat, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await open(tester, category: meat, locale: locale);
      for (final language in ['ar', 'fr', 'en']) {
        await tester.enterText(name(language), '');
      }
      await tapText(tester, l10n.save);

      expect(find.text(l10n.kindNameRequired), findsNWidgets(3));
      for (final words in [
        l10n.whichStoresFirst,
        l10n.whichStoresFirstHint,
        kinds.last.nameIn(locale.languageCode),
      ]) {
        await tester.ensureVisible(find.text(words));
      }
      await tapText(tester, l10n.deleteCategory);
      expect(
        find.text(
          l10n.deleteCategoryQuestion(meat.nameIn(locale.languageCode)),
        ),
        findsOneWidget,
      );
    });
  }
}
