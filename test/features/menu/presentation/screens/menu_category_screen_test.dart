import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/menu_category_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The form of a category of a restaurant's menu (the owner's ask,
/// 2026-12-30): its photo, its name, whether customers see it, and Delete.
/// It closes with the category as it is now, or with none once deleted.
void main() {
  late MockMenuCategoriesBloc bloc;
  late StreamController<MenuListState<MenuCategory>> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const pizzas = MenuCategory(
    id: 3,
    name: 'Pizzas',
    photoUrl: 'http://test.local/storage/categories/pizzas.jpg',
    dishes: 12,
    availableDishes: 10,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockMenuCategoriesBloc();
    states = StreamController<MenuListState<MenuCategory>>.broadcast();
    whenListen(
      bloc,
      states.stream,
      initialState: const MenuListState<MenuCategory>(),
    );
  });

  tearDown(() => states.close());

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    MenuCategory? category,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpOpener<Object?>(
    tester,
    (context) => Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<MenuCategoriesBloc>.value(
          value: bloc,
          child: MenuCategoryScreen(restaurantId: 5, category: category),
        ),
      ),
    ),
    locale: locale,
    themeMode: themeMode,
  );

  final name = find.byType(TextFormField);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  /// The one event the form sent.
  MenuListEvent sent() =>
      verify(() => bloc.add(captureAny())).captured.single as MenuListEvent;

  group('a new category', () {
    testWidgets('a name is enough: customers see it', (tester) async {
      await open(tester);
      expect(find.text(en.addCategory), findsOneWidget);
      expect(find.text(en.deleteCategory), findsNothing);

      await tester.enterText(name, ' Pizzas ');
      await tapText(tester, en.save);

      expect(
        sent(),
        const SaveCategoryEvent(
          CategoryDraft(restaurantId: 5, name: 'Pizzas', isShown: true),
        ),
      );
    });

    testWidgets('without a name nothing is sent, and it says so', (
      tester,
    ) async {
      await open(tester);

      await tester.enterText(name, '  ');
      await tapText(tester, en.save);

      expect(find.text(en.categoryNameRequired), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('hidden, with a photo', (tester) async {
      await open(tester);
      await tapText(tester, en.selectImage);
      await tester.tap(find.text(en.takePhoto));
      await settleFiles(tester);
      await tester.enterText(name, 'Pizzas');
      await tapText(tester, en.categoryShown);
      await tapText(tester, en.save);

      final draft = (sent() as SaveCategoryEvent).draft;
      expect(draft.photo!.path, imageCropper.cropped.single);
      expect(draft.isShown, isFalse);
    });
  });

  group('a category of the menu', () {
    testWidgets('opens filled in, and is saved under its own id', (
      tester,
    ) async {
      await open(tester, category: pizzas);
      expect(find.text(en.editCategory), findsOneWidget);
      expect(find.text('Pizzas'), findsOneWidget);

      await tester.enterText(name, 'Nos pizzas');
      await tapText(tester, en.save);

      expect(
        sent(),
        const SaveCategoryEvent(
          CategoryDraft(
            restaurantId: 5,
            id: 3,
            name: 'Nos pizzas',
            isShown: true,
          ),
        ),
      );
    });

    testWidgets('loses its photo once it is removed', (tester) async {
      await open(tester, category: pizzas);
      await tapText(tester, en.remove);
      await tapText(tester, en.save);

      expect((sent() as SaveCategoryEvent).draft.withoutPhoto, isTrue);
    });

    testWidgets('is deleted only once confirmed', (tester) async {
      await open(tester, category: pizzas);

      await tapText(tester, en.deleteCategory);
      expect(find.text(en.deleteCategoryQuestion('Pizzas')), findsOneWidget);
      await tester.tap(find.text(en.cancel));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));

      await tapText(tester, en.deleteCategory);
      await tester.tap(find.text(en.delete));
      await tester.pumpAndSettle();
      expect(sent(), const DeleteMenuRowEvent(3));
    });
  });

  group('the answer', () {
    testWidgets('while it is sent, nothing can be tapped', (tester) async {
      await open(tester, category: pizzas);
      states.add(const MenuListState(isSaving: true));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.save), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('saved, it closes with the category and says so', (
      tester,
    ) async {
      final closed = await open(tester);
      states.add(const MenuListState(saved: pizzas));
      await tester.pumpAndSettle();

      expect(await closed, (category: pizzas));
      expect(find.byType(MenuCategoryScreen), findsNothing);
      expect(find.text(en.categorySaved), findsOneWidget);
    });

    testWidgets('deleted, it closes with none and says so', (tester) async {
      final closed = await open(tester, category: pizzas);
      states.add(const MenuListState(isDeleted: true));
      await tester.pumpAndSettle();

      expect(await closed, (category: null));
      expect(find.text(en.categoryDeleted), findsOneWidget);
    });

    testWidgets('refused, it stays with what was typed and says why', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(name, 'Pizzas');
      states.add(const MenuListState(actionFailure: 'Trop de catégories'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Trop de catégories'), findsOneWidget);
      expect(find.text('Pizzas'), findsOneWidget);
    });
  });

  group('leaving', () {
    testWidgets('untouched, it closes at once', (tester) async {
      final closed = await open(tester, category: pizzas);
      await goBack(tester);

      expect(await closed, isNull);
      expect(find.byType(MenuCategoryScreen), findsNothing);
    });

    testWidgets('with something changed, it asks first', (tester) async {
      final closed = await open(tester, category: pizzas);
      await tapText(tester, en.categoryShown);
      await goBack(tester);
      expect(find.text(en.unsavedChanges), findsOneWidget);

      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });

    testWidgets('and can save from there', (tester) async {
      await open(tester);
      await tester.enterText(name, 'Pizzas');
      await tester.pump();
      await goBack(tester);
      await tester.tap(find.text(en.save).last);
      await tester.pumpAndSettle();

      expect((sent() as SaveCategoryEvent).draft.name, 'Pizzas');
      expect(find.byType(MenuCategoryScreen), findsOneWidget);
    });
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, category: pizzas, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await open(tester, category: pizzas, locale: locale);
      await tester.enterText(name, '');
      await tapText(tester, l10n.save);
      expect(find.text(l10n.categoryNameRequired), findsOneWidget);

      await tapText(tester, l10n.deleteCategory);
      expect(find.text(l10n.deleteCategoryQuestion('Pizzas')), findsOneWidget);
    });
  }
}
