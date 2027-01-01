import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_ingredients_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/screens/dish_screen.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/dish_ingredients_picker.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/dish_options_picker.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The form of a dish in the manager's hands (the owner's ask, 2026-12-30):
/// all the restaurant's own app has, and its category. A new dish can be
/// followed by another, to type a whole menu.
void main() {
  late MockDishesBloc dishes;
  late MockMenuCategoriesBloc categories;
  late MockMenuOptionsBloc options;
  late MockMenuIngredientsBloc ingredients;
  late StreamController<MenuListState<MenuItem>> states;
  late StreamController<MenuListState<MenuOption>> optionStates;
  final en = lookupAppLocalizations(const Locale('en'));

  const pizzas = MenuCategory(id: 3, name: 'Pizzas');
  const drinks = MenuCategory(id: 4, name: 'Drinks');
  const olives = MenuOption(id: 1, name: 'Olives');
  const onions = MenuOption(id: 2, name: 'Onions');
  const margherita = MenuItem(
    id: 21,
    categoryId: 3,
    name: 'Margherita',
    price: 450,
    photoUrl: 'http://test.local/storage/menu_items/margherita.jpg',
    preparationMinutes: 15,
    weightGrams: 380,
    ingredients: ['Tomato', 'Mozzarella'],
    searchKeywords: ['pitza'],
    options: {1: OptionState.extra},
  );
  const listed = MenuListState<MenuOption>(
    status: MenuListStatus.loaded,
    rows: [olives, onions],
  );

  const kitchen = MenuListState<MenuOption>(
    status: MenuListStatus.loaded,
    rows: [
      MenuOption(id: 11, name: 'Tomato'),
      MenuOption(id: 12, name: 'Mozzarella'),
      MenuOption(id: 13, name: 'Basil'),
    ],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    dishes = MockDishesBloc();
    categories = MockMenuCategoriesBloc();
    options = MockMenuOptionsBloc();
    ingredients = MockMenuIngredientsBloc();
    states = StreamController<MenuListState<MenuItem>>.broadcast();
    optionStates = StreamController<MenuListState<MenuOption>>.broadcast();
    whenListen(
      dishes,
      states.stream,
      initialState: const MenuListState<MenuItem>(),
    );
    whenListen(
      categories,
      const Stream<MenuListState<MenuCategory>>.empty(),
      initialState: const MenuListState<MenuCategory>(
        status: MenuListStatus.loaded,
        rows: [drinks, pizzas],
      ),
    );
  });

  tearDown(() {
    states.close();
    optionStates.close();
  });

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    MenuItem? dish,
    MenuListState<MenuOption> optionsState = listed,
    MenuListState<MenuOption> ingredientsState = kitchen,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(options, optionStates.stream, initialState: optionsState);
    whenListen(
      ingredients,
      const Stream<MenuListState<MenuOption>>.empty(),
      initialState: ingredientsState,
    );
    return pumpOpener<Object?>(
      tester,
      (context) => Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<DishesBloc>.value(value: dishes),
              BlocProvider<MenuCategoriesBloc>.value(value: categories),
              BlocProvider<MenuOptionsBloc>.value(value: options),
              BlocProvider<MenuIngredientsBloc>.value(value: ingredients),
            ],
            child: DishScreen(restaurantId: 5, category: pizzas, dish: dish),
          ),
        ),
      ),
      locale: locale,
      themeMode: themeMode,
    );
  }

  Finder field(String name) => find.byKey(ValueKey('dish.$name'));
  Finder listOf(Type picker) => find.descendant(
    of: find.byType(picker),
    matching: find.byType(DropdownButton2<int>),
  );
  final optionsList = listOf(DishOptionsPicker);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  /// Ticks or unticks options, or ingredients, in their list, which stays open
  /// meanwhile.
  Future<void> tick(
    WidgetTester tester,
    List<String> names, {
    Type picker = DishOptionsPicker,
  }) async {
    await tap(tester, listOf(picker));
    for (final name in names) {
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
  }

  Future<void> tickIngredients(WidgetTester tester, List<String> names) =>
      tick(tester, names, picker: DishIngredientsPicker);

  /// The box of the row of this [name], in the open list.
  IconData box(WidgetTester tester, String name) => tester
      .widget<Icon>(
        find.descendant(
          of: find.ancestor(
            of: find.descendant(
              of: find.byType(DropdownMenuItem<int>),
              matching: find.text(name),
            ),
            matching: find.byType(Row),
          ),
          matching: find.byType(Icon),
        ),
      )
      .icon!;

  /// The one event the form sent.
  MenuListEvent sent() =>
      verify(() => dishes.add(captureAny())).captured.single as MenuListEvent;

  /// What a new dish needs.
  Future<void> fillIn(
    WidgetTester tester, {
    String name = 'Margherita',
    String price = '450',
    String? minutes = '15',
  }) async {
    await tester.enterText(field('name'), name);
    await tester.enterText(field('price'), price);
    if (minutes != null) await tester.enterText(field('minutes'), minutes);
    // The page has done scrolling to the field typed in
    await tester.pumpAndSettle();
  }

  group('a new dish', () {
    testWidgets('a name, a price and a time are enough: in the category it '
        'was added from, available', (tester) async {
      await open(tester);
      expect(find.text(en.addDish), findsOneWidget);
      expect(find.text(en.deleteDish), findsNothing);

      await fillIn(tester, name: ' Margherita ');
      await tapText(tester, en.save);

      expect(
        sent(),
        const SaveDishEvent(
          MenuItemDraft(
            restaurantId: 5,
            categoryId: 3,
            name: 'Margherita',
            price: 450,
            preparationMinutes: 15,
            weightGrams: MenuItemDraft.notWeighed,
            isAvailable: true,
            searchKeywords: [],
          ),
        ),
      );
    });

    testWidgets('what it weighs is asked for once a driver\'s load is '
        'limited', (tester) async {
      publicSettings.values['weight_limit_enabled'] = true;
      await open(tester);
      await fillIn(tester);
      await tapText(tester, en.save);
      expect(find.text(en.itemWeightInvalid(100)), findsOneWidget);
      verifyNever(() => dishes.add(any()));

      await tester.enterText(field('weight'), '380');
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).draft.weightGrams, 380);

      // The owner's ask, 2027-01-01
      await tapText(tester, en.kilogramsAbbr);
      await tester.enterText(field('weight'), '1.5');
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).draft.weightGrams, 1500);
    });

    testWidgets('with everything it can have', (tester) async {
      await open(tester);
      await tapText(tester, en.selectImage);
      await tester.tap(find.text(en.takePhoto));
      await settleFiles(tester);
      await tapText(tester, en.itemAvailable);
      await fillIn(tester);
      for (final word in ['pitza', 'pizza']) {
        await tester.enterText(field('searchWord'), word);
        await tap(tester, field('searchWord.add'));
      }
      await tickIngredients(tester, ['Tomato', 'Basil']);
      await tap(tester, field('category'));
      await tester.tap(find.text('Drinks').last);
      await tester.pumpAndSettle();
      await tick(tester, ['Olives', 'Onions']);
      await tapText(tester, en.save);

      final event = sent() as SaveDishEvent;
      expect(event.draft.photo!.path, imageCropper.cropped.single);
      expect(event.draft.isAvailable, isFalse);
      expect(event.draft.searchKeywords, ['pitza', 'pizza']);
      expect(event.draft.ingredients, ['Tomato', 'Basil']);
      expect(event.draft.categoryId, 4);
      expect(event.ticks, {1: OptionState.normal, 2: OptionState.normal});
    });

    testWidgets('a word typed but not added goes with it; one there already '
        'is not written twice', (tester) async {
      await open(tester);
      await fillIn(tester);
      for (final (typed, words) in [
        ('pitza', ['pitza']),
        ('pizza', ['pitza', 'pizza']),
      ]) {
        await tester.enterText(field('searchWord'), 'pitza');
        await tap(tester, field('searchWord.add'));
        await tester.enterText(field('searchWord'), typed);
        await tapText(tester, en.save);

        expect((sent() as SaveDishEvent).draft.searchKeywords, words);
      }
    });

    testWidgets('without what it needs nothing is sent: each says so, the '
        'first one in sight', (tester) async {
      await open(tester);
      await tapText(tester, en.save);

      expect(find.text(en.dishNameRequired).hitTestable(), findsOneWidget);
      expect(find.text(en.wholePriceRequired), findsOneWidget);
      expect(find.text(en.preparationMinutesRequired), findsOneWidget);
      verifyNever(() => dishes.add(any()));
    });

    testWidgets('a price or a time out of range is refused', (tester) async {
      await open(tester);
      for (final (price, minutes, isPriceWrong) in [
        ('0', '15', true),
        ('100000', '15', false), // Five digits at most can be typed
        ('450', '301', null),
        ('450', '0', null),
      ]) {
        await fillIn(tester, price: price, minutes: minutes);
        if (isPriceWrong == false) {
          expect(
            tester.widget<TextField>(
              find.descendant(
                of: field('price'),
                matching: find.byType(TextField),
              ),
            ).controller!.text,
            '10000',
          );
          continue;
        }
        await tapText(tester, en.save);
        expect(
          find.text(
            isPriceWrong == true
                ? en.wholePriceRequired
                : en.preparationMinutesRequired,
          ),
          findsOneWidget,
        );
      }
      verifyNever(() => dishes.add(any()));
    });
  });

  group('another after it', () {
    testWidgets('starts empty, with the category, the time and the options '
        'kept', (tester) async {
      final closed = await open(tester);
      await tapText(tester, en.selectImage);
      await tester.tap(find.text(en.takePhoto));
      await settleFiles(tester);
      await fillIn(tester);
      await tester.enterText(field('weight'), '380');
      await tickIngredients(tester, ['Tomato']);
      await tick(tester, ['Olives']);
      await tapText(tester, en.saveAndAddAnother);
      expect((sent() as SaveDishEvent).draft.weightGrams, 380);

      states.add(const MenuListState(saved: margherita));
      await tester.pumpAndSettle();
      expect(find.text(en.dishSaved), findsOneWidget);
      expect(find.byType(DishScreen), findsOneWidget);
      expect(find.text('Tomato'), findsNothing);
      expect(find.text(en.dishNameRequired), findsNothing);
      expect(
        tester.widget<EditableText>(
          find.descendant(
            of: field('name'),
            matching: find.byType(EditableText),
          ),
        ).focusNode.hasFocus,
        isTrue,
      );

      await fillIn(tester, name: 'Four cheeses', price: '700', minutes: null);
      await tapText(tester, en.save);
      expect(
        sent(),
        const SaveDishEvent(
          MenuItemDraft(
            restaurantId: 5,
            categoryId: 3,
            name: 'Four cheeses',
            price: 700,
            preparationMinutes: 15,
            weightGrams: MenuItemDraft.notWeighed,
            isAvailable: true,
            searchKeywords: [],
          ),
          ticks: {1: OptionState.normal},
        ),
      );

      // Saved with the other button, it closes this time
      states.add(const MenuListState(isSaving: true));
      states.add(const MenuListState(saved: margherita));
      await tester.pumpAndSettle();
      await closed;
      expect(find.byType(DishScreen), findsNothing);
    });

    testWidgets('left before anything is typed, it closes at once', (
      tester,
    ) async {
      await open(tester);
      await fillIn(tester);
      await tick(tester, ['Olives']);
      await tapText(tester, en.saveAndAddAnother);
      states.add(const MenuListState(saved: margherita));
      await tester.pumpAndSettle();

      await goBack(tester);
      expect(find.byType(DishScreen), findsNothing);
    });
  });

  group('a dish of the menu', () {
    testWidgets('opens filled in; only its own changes go', (tester) async {
      await open(tester, dish: margherita);
      expect(find.text(en.editDish), findsOneWidget);
      expect(find.text(en.saveAndAddAnother), findsNothing);
      for (final text in [
        'Margherita',
        '450',
        '15',
        '380',
        'Tomato',
        'Mozzarella',
        'pitza',
        'Pizzas',
        'Olives',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }

      await tester.enterText(field('price'), '500');
      await tapText(tester, en.save);

      expect(
        sent(),
        const SaveDishEvent(
          MenuItemDraft(
            restaurantId: 5,
            id: 21,
            name: 'Margherita',
            price: 500,
            preparationMinutes: 15,
            weightGrams: 380,
            isAvailable: true,
            searchKeywords: ['pitza'],
          ),
        ),
        reason:
            'neither its category, nor its options, nor its ingredients: '
            'one renamed or deleted since the dish was read stays so',
      );
    });

    testWidgets('moves to another category, loses its photo, a word and an '
        'option', (tester) async {
      await open(tester, dish: margherita);
      await tapText(tester, en.remove);
      await tap(
        tester,
        find.descendant(
          of: find.widgetWithText(Chip, 'Tomato'),
          matching: find.byTooltip('Delete'),
        ),
      );
      await tap(tester, field('category'));
      await tester.tap(find.text('Drinks').last);
      await tester.pumpAndSettle();
      await tick(tester, ['Olives']);
      await tapText(tester, en.save);

      final event = sent() as SaveDishEvent;
      expect(event.draft.withoutPhoto, isTrue);
      expect(event.draft.ingredients, ['Mozzarella']);
      expect(event.draft.categoryId, 4);
      expect(event.ticks, isEmpty);
    });

    testWidgets('is deleted only once confirmed', (tester) async {
      await open(tester, dish: margherita);

      await tapText(tester, en.deleteDish);
      expect(find.text(en.deleteItemQuestion('Margherita')), findsOneWidget);
      await tester.tap(find.text(en.delete));
      await tester.pumpAndSettle();
      expect(sent(), const DeleteMenuRowEvent(21));

      states.add(const MenuListState(isDeleted: true));
      await tester.pumpAndSettle();
      expect(find.byType(DishScreen), findsNothing);
      expect(find.text(en.dishDeleted), findsOneWidget);
    });
  });

  group('the options', () {
    testWidgets('each ticked one says how the dish comes with it', (
      tester,
    ) async {
      await open(tester, dish: margherita);
      expect(find.text(en.dishOptionsCaption), findsOneWidget);
      expect(
        tester
            .widget<SegmentedButton<OptionState>>(
              find.byType(SegmentedButton<OptionState>),
            )
            .selected,
        {OptionState.extra},
      );

      await tick(tester, ['Onions']);
      expect(find.byType(SegmentedButton<OptionState>), findsNWidgets(2));
      await tap(tester, find.text(en.optionNo).last);
      await tapText(tester, en.save);

      expect((sent() as SaveDishEvent).ticks, {
        1: OptionState.extra,
        2: OptionState.no,
      });
    });

    testWidgets('a long name is whole in the list', (tester) async {
      const cheese = 'Fromage râpé supplémentaire';
      await open(
        tester,
        optionsState: const MenuListState(
          status: MenuListStatus.loaded,
          rows: [olives, MenuOption(id: 3, name: cheese)],
        ),
      );
      await tap(tester, optionsList);

      final name = tester.renderObject<RenderParagraph>(find.text(cheese));
      expect(
        name.size.height,
        greaterThanOrEqualTo(name.getMaxIntrinsicHeight(name.size.width)),
      );
    });

    testWidgets('are ticked all at once, those already ticked as they come, '
        'then unticked all at once', (tester) async {
      await open(tester, dish: margherita);
      await tap(tester, optionsList);
      expect(box(tester, en.selectAll), Icons.indeterminate_check_box);

      await tester.tap(find.text(en.selectAll));
      await tester.pumpAndSettle();
      for (final name in [en.selectAll, 'Olives', 'Onions']) {
        expect(box(tester, name), Icons.check_box, reason: name);
      }
      expect(
        tester
            .widgetList<SegmentedButton<OptionState>>(
              find.byType(SegmentedButton<OptionState>, skipOffstage: false),
            )
            .map((button) => button.selected.single),
        [OptionState.extra, OptionState.normal],
      );

      await tester.tap(find.text(en.selectAll));
      await tester.pumpAndSettle();
      for (final name in [en.selectAll, 'Olives', 'Onions']) {
        expect(box(tester, name), Icons.check_box_outline_blank, reason: name);
      }
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).ticks, isEmpty);
    });

    testWidgets('ticked one by one, the box of them all follows', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, optionsList);
      expect(box(tester, en.selectAll), Icons.check_box_outline_blank);

      await tester.tap(find.text('Olives'));
      await tester.pumpAndSettle();
      expect(box(tester, en.selectAll), Icons.indeterminate_check_box);

      await tester.tap(find.text('Onions'));
      await tester.pumpAndSettle();
      expect(box(tester, en.selectAll), Icons.check_box);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      // Two at least, and more on a larger screen
      for (final (width, perRow) in const [
        (320.0, 2),
        (360.0, 2),
        (600.0, 3),
      ]) {
        testWidgets('$perRow ticked ones stand on a row of a ${width.toInt()} '
            'px screen in ${locale.languageCode}, their words whole', (
          tester,
        ) async {
          const long = 'Sauce algérienne maison, piquante';
          await open(
            tester,
            dish: margherita,
            locale: locale,
            optionsState: const MenuListState(
              status: MenuListStatus.loaded,
              rows: [olives, onions, MenuOption(id: 3, name: long)],
            ),
          );
          usePhoneScreen(tester, size: Size(width, 780));
          await tester.pumpAndSettle();
          await tick(tester, [lookupAppLocalizations(locale).selectAll]);

          final boxes = find.byType(
            SegmentedButton<OptionState>,
            skipOffstage: false,
          );
          expect(boxes, findsNWidgets(3));
          final columns = {
            for (final button in boxes.evaluate())
              (button.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
          };
          expect(columns, hasLength(perRow));
          expect(find.text(long, skipOffstage: false), findsOneWidget);
          for (final label in tester.renderObjectList<RenderFittedBox>(
            find.descendant(
              of: boxes,
              matching: find.byType(FittedBox, skipOffstage: false),
              skipOffstage: false,
            ),
          )) {
            expect(
              label.size.width / label.child!.size.width,
              greaterThan(0.9),
              reason: 'hardly shrunk: the three read the same size',
            );
          }
        });
      }
    }

    testWidgets('are not written from here: the menu\'s page does it', (
      tester,
    ) async {
      await open(tester, dish: margherita);

      expect(find.byIcon(Icons.tune, skipOffstage: false), findsNothing);
    });

    testWidgets('one deleted since the dish was read leaves it', (
      tester,
    ) async {
      await open(tester, dish: margherita);

      optionStates.add(listed.copyWith(rows: const [onions]));
      await tester.pumpAndSettle();
      expect(find.byType(SegmentedButton<OptionState>), findsNothing);

      // Nothing was changed on the form itself
      await goBack(tester);
      expect(find.byType(DishScreen), findsNothing);
    });

    testWidgets('of a restaurant that has none: where to add them', (
      tester,
    ) async {
      await open(
        tester,
        optionsState: const MenuListState(status: MenuListStatus.loaded),
      );

      expect(find.text(en.noOptionsYet), findsOneWidget);
      expect(find.text(en.chooseDishOptions), findsNothing);
    });

    testWidgets('not read: why, and Retry; those of the dish stay', (
      tester,
    ) async {
      await open(
        tester,
        dish: margherita,
        optionsState: const MenuListState(
          status: MenuListStatus.error,
          errorMessage: 'Server down',
        ),
      );
      expect(find.text('Server down'), findsOneWidget);

      await tapText(tester, en.retry);
      verify(() => options.add(const LoadMenuListEvent())).called(1);
      await tester.enterText(field('price'), '500');
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).ticks, isNull);
    });
  });

  group('the ingredients', () {
    testWidgets('are ticked in a list, and shown under it', (tester) async {
      await open(tester, dish: margherita);
      await tap(tester, listOf(DishIngredientsPicker));
      expect(find.text(en.selectAll), findsNothing);
      for (final (name, icon) in [
        ('Mozzarella', Icons.check_box),
        ('Basil', Icons.check_box_outline_blank),
      ]) {
        expect(box(tester, name), icon, reason: name);
      }

      await tester.tap(find.text('Mozzarella').last);
      await tester.tap(find.text('Basil').last);
      await tester.pumpAndSettle();
      expect(box(tester, 'Mozzarella'), Icons.check_box_outline_blank);
      expect(box(tester, 'Basil'), Icons.check_box);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(Chip, 'Basil'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'Mozzarella'), findsNothing);
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).draft.ingredients, ['Tomato', 'Basil']);
    });

    testWidgets('ticked then unticked, nothing has changed', (tester) async {
      await open(tester, dish: margherita);
      await tickIngredients(tester, ['Tomato']);
      await tickIngredients(tester, ['Tomato']);

      await goBack(tester);
      expect(find.byType(DishScreen), findsNothing);
    });

    testWidgets('with one the restaurant is out of, the dish cannot be '
        'ordered', (tester) async {
      await open(
        tester,
        dish: margherita,
        ingredientsState: const MenuListState(
          status: MenuListStatus.loaded,
          rows: [
            MenuOption(id: 11, name: 'Tomato', isAvailable: false),
            MenuOption(id: 13, name: 'Basil', isAvailable: false),
          ],
        ),
      );

      expect(find.text(en.dishMissing('Tomato')), findsOneWidget);
    });

    testWidgets('of a restaurant that has none: where to add them', (
      tester,
    ) async {
      await open(
        tester,
        ingredientsState: const MenuListState(status: MenuListStatus.loaded),
      );

      expect(find.text(en.noIngredientsYet), findsOneWidget);
      expect(find.text(en.chooseDishIngredients), findsNothing);
    });

    testWidgets('not read: why, and Retry; those of the dish stay', (
      tester,
    ) async {
      await open(
        tester,
        dish: margherita,
        ingredientsState: const MenuListState(
          status: MenuListStatus.error,
          errorMessage: 'Server down',
        ),
      );
      expect(find.text('Server down'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'Tomato'), findsOneWidget);

      await tapText(tester, en.retry);
      verify(() => ingredients.add(const LoadMenuListEvent())).called(1);
    });

    testWidgets('are kept whole when the options alone are refused: one taken '
        'off after that goes too', (tester) async {
      await open(tester);
      await fillIn(tester);
      await tickIngredients(tester, ['Tomato']);
      await tick(tester, ['Olives']);
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).draft.ingredients, ['Tomato']);
      states.add(
        const MenuListState(saved: margherita, actionFailure: 'No network'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tickIngredients(tester, ['Tomato']);
      await tapText(tester, en.save);
      expect((sent() as SaveDishEvent).draft.ingredients, isEmpty);
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('are whole on a small phone in ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        await open(
          tester,
          dish: margherita,
          locale: locale,
          ingredientsState: const MenuListState(
            status: MenuListStatus.loaded,
            rows: [
              MenuOption(id: 11, name: 'Tomato', isAvailable: false),
              MenuOption(id: 12, name: 'Mozzarella', isAvailable: false),
            ],
          ),
        );
        usePhoneScreen(tester, size: const Size(320, 640));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.text(l10n.dishMissing('Tomato, Mozzarella')),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.chooseDishIngredients), findsOneWidget);
        expectWholeWords(tester);
      });
    }
  });

  group('the answer', () {
    testWidgets('while it is sent, nothing can be tapped', (tester) async {
      await open(tester, dish: margherita);
      await tester.ensureVisible(find.text(en.save));
      await tester.pumpAndSettle();
      states.add(const MenuListState(isSaving: true));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.save), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => dishes.add(any()));
    });

    testWidgets('refused, it stays with what was typed and says why', (
      tester,
    ) async {
      await open(tester);
      await fillIn(tester);
      states.add(const MenuListState(actionFailure: 'Catégorie introuvable'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Catégorie introuvable'), findsOneWidget);
      expect(find.text('Margherita'), findsOneWidget);
    });

    testWidgets('its options alone refused: a second try saves this dish, '
        'and adds no other', (tester) async {
      await open(tester);
      await fillIn(tester);
      await tick(tester, ['Olives']);
      await tapText(tester, en.save);
      sent();
      states.add(
        const MenuListState(saved: margherita, actionFailure: 'No network'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('No network'), findsOneWidget);
      expect(find.byType(DishScreen), findsOneWidget);

      await goBack(tester);
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tap(find.text(en.save).last);
      await tester.pumpAndSettle();
      final event = sent() as SaveDishEvent;
      expect(event.draft.id, 21);
      expect(event.ticks, {1: OptionState.normal});
    });
  });

  group('leaving', () {
    testWidgets('untouched, it closes at once', (tester) async {
      await open(tester, dish: margherita);
      await goBack(tester);

      expect(find.byType(DishScreen), findsNothing);
    });

    for (final (what, change) in <(String, Future<void> Function(WidgetTester))>[
      ('a word half typed', (tester) async {
        await tester.enterText(field('searchWord'), 'piz');
        await tester.pump();
      }),
      (
        'an ingredient ticked',
        (tester) => tickIngredients(tester, ['Basil']),
      ),
      ('another weight', (tester) async {
        await tester.enterText(field('weight'), '');
        await tester.pump();
      }),
      ('an option ticked', (tester) => tick(tester, ['Onions'])),
      ('a dish off sale', (tester) => tapText(tester, en.itemAvailable)),
    ]) {
      testWidgets('with $what, it asks first', (tester) async {
        await open(tester, dish: margherita);
        await change(tester);
        await goBack(tester);

        expect(find.text(en.unsavedChanges), findsOneWidget);
        await tester.tap(find.text(en.discard));
        await tester.pumpAndSettle();
        expect(find.byType(DishScreen), findsNothing);
        verifyNever(() => dishes.add(any()));
      });
    }
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, dish: margherita, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      publicSettings.values['weight_limit_enabled'] = true;
      await open(tester, locale: locale);
      await tapText(tester, l10n.saveAndAddAnother);

      for (final text in [
        l10n.dishNameRequired,
        l10n.wholePriceRequired,
        l10n.preparationMinutesRequired,
        l10n.itemWeightInvalid(100),
        l10n.searchWordsHint,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text(l10n.chooseDishOptions), findsOneWidget);
      await tap(tester, optionsList);
      await tester.tap(find.text('Olives').last);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text(l10n.dishOptionsCaption), findsOneWidget);
      expect(find.text(l10n.optionExtra), findsOneWidget);
    });
  }
}
