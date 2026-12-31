import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/data/models/menu_models.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../menu_json.dart';

/// A restaurant's three lists in the manager's hands (the owner's ask,
/// 2026-12-30): its categories, a category's dishes and its options. They
/// share one bloc, which reads a list whole and changes it once at a time;
/// what they share is checked on the categories.
void main() {
  const refused = Left<Failure, Never>(ServerFailure('Refusé'));

  setUpAll(registerFallbacks);

  group('the categories', () {
    late MockGetMenuCategoriesUseCase getCategories;
    late MockSaveMenuCategoryUseCase saveCategory;
    late MockDeleteMenuCategoryUseCase deleteCategory;
    late MockOrderMenuCategoriesUseCase orderCategories;

    final pizzas = MenuCategoryModel.fromJson(menuCategoryJson());
    final drinks = MenuCategoryModel.fromJson(
      menuCategoryJson(id: 8, name: 'Boissons', active: false),
    );
    final grill = MenuCategoryModel.fromJson(
      menuCategoryJson(id: 9, name: 'Grillades'),
    );

    MenuCategoriesBloc build() => MenuCategoriesBloc(
      restaurantId: 4,
      getCategories: getCategories,
      saveCategory: saveCategory,
      deleteCategory: deleteCategory,
      orderCategories: orderCategories,
    );

    MenuListState<MenuCategory> listOf(
      List<MenuCategory> rows, {
      bool isSaving = false,
      MenuCategory? saved,
      bool isDeleted = false,
      String? actionFailure,
    }) => MenuListState(
      status: MenuListStatus.loaded,
      rows: rows,
      isSaving: isSaving,
      saved: saved,
      isDeleted: isDeleted,
      actionFailure: actionFailure,
    );

    setUp(() {
      getCategories = MockGetMenuCategoriesUseCase();
      saveCategory = MockSaveMenuCategoryUseCase();
      deleteCategory = MockDeleteMenuCategoryUseCase();
      orderCategories = MockOrderMenuCategoriesUseCase();
      when(
        () => getCategories(4),
      ).thenAnswer((_) async => Right([pizzas, drinks]));
    });

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'are read',
      build: build,
      act: (bloc) => bloc.add(const LoadMenuListEvent()),
      expect: () => [
        const MenuListState<MenuCategory>(),
        listOf([pizzas, drinks]),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'say why they could not be',
      setUp: () => when(() => getCategories(4)).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) => bloc.add(const LoadMenuListEvent()),
      expect: () => const [
        MenuListState<MenuCategory>(),
        MenuListState<MenuCategory>(
          status: MenuListStatus.error,
          errorMessage: 'Refusé',
        ),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'stay when they cannot be read again, and say why each time',
      setUp: () => when(() => getCategories(4)).thenAnswer((_) async => refused),
      build: build,
      seed: () => listOf([pizzas]),
      act: (bloc) async {
        bloc.add(const LoadMenuListEvent());
        await flushAsync();
        bloc.add(const LoadMenuListEvent());
      },
      expect: () => [
        listOf([pizzas], actionFailure: 'Refusé'),
        listOf([pizzas]),
        listOf([pizzas], actionFailure: 'Refusé'),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'are in their new order at once',
      setUp: () => when(
        () => orderCategories(const MenuOrder(restaurantId: 4, ids: [8, 3])),
      ).thenAnswer((_) async => const Right(unit)),
      build: build,
      seed: () => listOf([pizzas, drinks]),
      act: (bloc) => bloc.add(const MoveMenuRowEvent(0, 1)),
      expect: () => [
        listOf([drinks, pizzas], isSaving: true),
        listOf([drinks, pizzas]),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'are back in the old one when the server refuses',
      setUp: () =>
          when(() => orderCategories(any())).thenAnswer((_) async => refused),
      build: build,
      seed: () => listOf([pizzas, drinks]),
      act: (bloc) => bloc.add(const MoveMenuRowEvent(1, 0)),
      expect: () => [
        listOf([drinks, pizzas], isSaving: true),
        listOf([pizzas, drinks], actionFailure: 'Refusé'),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'show one switched off at once, and only its switch is sent',
      setUp: () => when(
        () => saveCategory(
          const CategoryDraft(restaurantId: 4, id: 3, isShown: false),
        ),
      ).thenAnswer((_) async => Right(pizzas.withShown(false))),
      build: build,
      seed: () => listOf([pizzas, drinks]),
      act: (bloc) => bloc.add(const SwitchMenuRowEvent(3, false)),
      expect: () => [
        listOf([pizzas.withShown(false), drinks], isSaving: true),
        listOf(
          [pizzas.withShown(false), drinks],
          saved: pizzas.withShown(false),
        ),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'tell their form of the category it saved',
      setUp: () =>
          when(() => saveCategory(any())).thenAnswer((_) async => Right(drinks)),
      build: build,
      act: (bloc) => bloc.add(
        const SaveCategoryEvent(CategoryDraft(restaurantId: 4, name: 'Boissons')),
      ),
      expect: () => [
        const MenuListState<MenuCategory>(isSaving: true),
        MenuListState<MenuCategory>(saved: drinks),
      ],
      verify: (_) => verify(
        () => saveCategory(
          const CategoryDraft(restaurantId: 4, name: 'Boissons'),
        ),
      ).called(1),
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'tell it that it deleted one',
      setUp: () => when(
        () => deleteCategory((restaurantId: 4, id: 3)),
      ).thenAnswer((_) async => const Right(unit)),
      build: build,
      act: (bloc) => bloc.add(const DeleteMenuRowEvent(3)),
      expect: () => const [
        MenuListState<MenuCategory>(isSaving: true),
        MenuListState<MenuCategory>(isDeleted: true),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'keep one that still holds dishes, and say why',
      setUp: () =>
          when(() => deleteCategory(any())).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) => bloc.add(const DeleteMenuRowEvent(3)),
      expect: () => const [
        MenuListState<MenuCategory>(isSaving: true),
        MenuListState<MenuCategory>(actionFailure: 'Refusé'),
      ],
    );

    blocTest<MenuCategoriesBloc, MenuListState<MenuCategory>>(
      'change once at a time: a second tap meanwhile sends nothing',
      setUp: () => when(() => orderCategories(any())).thenAnswer(
        (_) => Completer<Either<Failure, Unit>>().future,
      ),
      build: build,
      seed: () => listOf([pizzas, drinks]),
      act: (bloc) => bloc
        ..add(const MoveMenuRowEvent(0, 1))
        ..add(const MoveMenuRowEvent(0, 1))
        ..add(const SwitchMenuRowEvent(3, false))
        ..add(const DeleteMenuRowEvent(3))
        ..add(const LoadMenuListEvent()),
      verify: (_) {
        verify(() => orderCategories(any())).called(1);
        verifyNever(() => saveCategory(any()));
        verifyNever(() => deleteCategory(any()));
        verifyNever(() => getCategories(any()));
      },
    );

    // The page reads its list as a form closes over it: what the form added
    // is not lost to a switch tapped, or a card dragged, at that moment
    group('are read again after a change', () {
      late Completer<Either<Failure, Unit>> change;
      late List<Completer<Either<Failure, List<MenuCategory>>>> reads;
      late MenuCategoriesBloc bloc;

      setUp(() {
        change = Completer();
        when(() => orderCategories(any())).thenAnswer((_) => change.future);
        reads = [];
        when(() => getCategories(4)).thenAnswer((_) {
          reads.add(Completer());
          return reads.last.future;
        });
        bloc = build()..emit(listOf([pizzas, drinks]));
        addTearDown(bloc.close);
      });

      test('when they were asked for before it: the old list does not undo '
          'it', () async {
        bloc
          ..add(const LoadMenuListEvent())
          ..add(const MoveMenuRowEvent(0, 1));
        await pumpEventQueue();
        change.complete(const Right(unit));
        await pumpEventQueue();
        reads.single.complete(Right([pizzas, drinks]));
        await pumpEventQueue();
        expect(bloc.state, listOf([drinks, pizzas]));

        reads.last.complete(Right([drinks, pizzas, grill]));
        await pumpEventQueue();
        expect(bloc.state, listOf([drinks, pizzas, grill]));
        expect(reads, hasLength(2));
      });

      test('when they were asked for during it', () async {
        bloc
          ..add(const MoveMenuRowEvent(0, 1))
          ..add(const LoadMenuListEvent());
        await pumpEventQueue();
        expect(reads, isEmpty);

        change.complete(const Right(unit));
        await pumpEventQueue();
        reads.single.complete(Right([drinks, pizzas, grill]));
        await pumpEventQueue();
        expect(bloc.state, listOf([drinks, pizzas, grill]));
      });

      test('when they are answered during it', () async {
        bloc
          ..add(const LoadMenuListEvent())
          ..add(const MoveMenuRowEvent(0, 1));
        await pumpEventQueue();
        reads.single.complete(Right([pizzas, drinks]));
        await pumpEventQueue();
        expect(bloc.state, listOf([drinks, pizzas], isSaving: true));

        change.complete(const Right(unit));
        await pumpEventQueue();
        reads.last.complete(Right([drinks, pizzas, grill]));
        await pumpEventQueue();
        expect(bloc.state, listOf([drinks, pizzas, grill]));
      });
    });
  });

  group('the dishes of a category', () {
    late MockGetDishesUseCase getDishes;
    late MockSaveMenuItemUseCase saveItem;
    late MockTickDishOptionsUseCase tickOptions;
    late MockDeleteMenuItemUseCase deleteItem;
    late MockOrderDishesUseCase orderDishes;

    final margherita = MenuItemModel.fromJson(dishJson());
    final cheese = MenuItemModel.fromJson(
      dishJson(id: 22, name: 'Quatre fromages', available: false),
    );
    const draft = MenuItemDraft(restaurantId: 4, categoryId: 3, name: 'Margherita');

    DishesBloc build() => DishesBloc(
      category: (restaurantId: 4, id: 3),
      getDishes: getDishes,
      saveItem: saveItem,
      tickOptions: tickOptions,
      deleteItem: deleteItem,
      orderDishes: orderDishes,
    );

    MenuListState<MenuItem> listOf(
      List<MenuItem> rows, {
      bool isSaving = false,
      MenuItem? saved,
    }) => MenuListState(
      status: MenuListStatus.loaded,
      rows: rows,
      isSaving: isSaving,
      saved: saved,
    );

    setUp(() {
      getDishes = MockGetDishesUseCase();
      saveItem = MockSaveMenuItemUseCase();
      tickOptions = MockTickDishOptionsUseCase();
      deleteItem = MockDeleteMenuItemUseCase();
      orderDishes = MockOrderDishesUseCase();
      when(() => saveItem(any())).thenAnswer((_) async => Right(margherita));
    });

    blocTest<DishesBloc, MenuListState<MenuItem>>(
      'are read, moved and deleted in that category',
      setUp: () {
        when(
          () => getDishes((restaurantId: 4, id: 3)),
        ).thenAnswer((_) async => Right([margherita, cheese]));
        when(
          () => orderDishes(
            const MenuOrder(restaurantId: 4, categoryId: 3, ids: [22, 21]),
          ),
        ).thenAnswer((_) async => const Right(unit));
        when(
          () => deleteItem((restaurantId: 4, id: 22)),
        ).thenAnswer((_) async => const Right(unit));
      },
      build: build,
      act: (bloc) async {
        bloc.add(const LoadMenuListEvent());
        await pumpEventQueue();
        bloc.add(const MoveMenuRowEvent(1, 0));
        await pumpEventQueue();
        bloc.add(const DeleteMenuRowEvent(22));
      },
      skip: 2,
      expect: () => [
        listOf([cheese, margherita], isSaving: true),
        listOf([cheese, margherita]),
        listOf([cheese, margherita], isSaving: true),
        listOf([cheese, margherita]).copyWith(isDeleted: true),
      ],
    );

    blocTest<DishesBloc, MenuListState<MenuItem>>(
      'show one switched off at once',
      build: build,
      seed: () => listOf([margherita, cheese]),
      act: (bloc) => bloc.add(const SwitchMenuRowEvent(21, false)),
      expect: () => [
        listOf([margherita.withAvailable(false), cheese], isSaving: true),
        listOf([margherita.withAvailable(false), cheese], saved: margherita),
      ],
      verify: (_) => verify(
        () => saveItem(
          const MenuItemDraft(restaurantId: 4, id: 21, isAvailable: false),
        ),
      ).called(1),
    );

    blocTest<DishesBloc, MenuListState<MenuItem>>(
      'a new one gets its options once it has an id',
      setUp: () => when(
        () => tickOptions(
          const DishTicks(
            restaurantId: 4,
            dishId: 21,
            ticks: {1: OptionState.no},
          ),
        ),
      ).thenAnswer((_) async => const Right(unit)),
      build: build,
      act: (bloc) =>
          bloc.add(const SaveDishEvent(draft, ticks: {1: OptionState.no})),
      expect: () => [
        const MenuListState<MenuItem>(isSaving: true),
        MenuListState<MenuItem>(saved: margherita),
      ],
      verify: (_) => verifyInOrder([
        () => saveItem(draft),
        () => tickOptions(any()),
      ]),
    );

    blocTest<DishesBloc, MenuListState<MenuItem>>(
      'one whose options are refused is said to be saved all the same: its '
      'form must not add it twice',
      setUp: () =>
          when(() => tickOptions(any())).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) =>
          bloc.add(const SaveDishEvent(draft, ticks: {1: OptionState.no})),
      expect: () => [
        const MenuListState<MenuItem>(isSaving: true),
        MenuListState<MenuItem>(saved: margherita, actionFailure: 'Refusé'),
      ],
    );

    blocTest<DishesBloc, MenuListState<MenuItem>>(
      'one refused sends no options, and options left as they were are not '
      'sent',
      build: build,
      act: (bloc) async {
        bloc.add(const SaveDishEvent(draft));
        await pumpEventQueue();
        when(() => saveItem(any())).thenAnswer((_) async => refused);
        bloc.add(const SaveDishEvent(draft, ticks: {1: OptionState.no}));
      },
      expect: () => [
        const MenuListState<MenuItem>(isSaving: true),
        MenuListState<MenuItem>(saved: margherita),
        const MenuListState<MenuItem>(isSaving: true),
        const MenuListState<MenuItem>(actionFailure: 'Refusé'),
      ],
      verify: (_) => verifyNever(() => tickOptions(any())),
    );
  });

  group('the options', () {
    late MockGetMenuOptionsUseCase getOptions;
    late MockSaveMenuOptionUseCase saveOption;
    late MockDeleteMenuOptionUseCase deleteOption;
    late MockOrderMenuOptionsUseCase orderOptions;

    final olives = MenuOptionModel.fromJson(menuOptionJson());
    final cheese = MenuOptionModel.fromJson(
      menuOptionJson(id: 2, name: 'Fromage'),
    );

    MenuListState<MenuOption> listOf(
      List<MenuOption> rows, {
      bool isSaving = false,
      bool isDeleted = false,
    }) => MenuListState(
      status: MenuListStatus.loaded,
      rows: rows,
      isSaving: isSaving,
      isDeleted: isDeleted,
    );

    setUp(() {
      getOptions = MockGetMenuOptionsUseCase();
      saveOption = MockSaveMenuOptionUseCase();
      deleteOption = MockDeleteMenuOptionUseCase();
      orderOptions = MockOrderMenuOptionsUseCase();
      when(() => getOptions(4)).thenAnswer((_) async => Right([olives]));
    });

    MenuOptionsBloc build() => MenuOptionsBloc(
      restaurantId: 4,
      getOptions: getOptions,
      saveOption: saveOption,
      deleteOption: deleteOption,
      orderOptions: orderOptions,
    );

    blocTest<MenuOptionsBloc, MenuListState<MenuOption>>(
      'are after each change what the server answers',
      setUp: () {
        when(
          () => saveOption((
            restaurantId: 4,
            id: null,
            name: 'Fromage',
            isAvailable: null,
          )),
        ).thenAnswer((_) async => Right([olives, cheese]));
        when(
          () => orderOptions(const MenuOrder(restaurantId: 4, ids: [2, 1])),
        ).thenAnswer((_) async => Right([cheese, olives]));
        when(
          () => deleteOption((restaurantId: 4, id: 1)),
        ).thenAnswer((_) async => Right([cheese]));
      },
      build: build,
      act: (bloc) async {
        for (final event in const [
          LoadMenuListEvent(),
          SaveOptionEvent(name: 'Fromage'),
          MoveMenuRowEvent(1, 0),
          DeleteMenuRowEvent(1),
        ]) {
          bloc.add(event);
          await pumpEventQueue();
        }
      },
      skip: 1,
      expect: () => [
        listOf([olives]),
        listOf([olives], isSaving: true),
        listOf([olives, cheese]),
        listOf([cheese, olives], isSaving: true),
        listOf([cheese, olives]),
        listOf([cheese, olives], isSaving: true),
        listOf([cheese], isDeleted: true),
      ],
    );

    for (final (what, answer, after) in [
      (
        'switched off, one shows so at once, and stays in the list',
        Right<Failure, List<MenuOption>>([olives.withAvailable(false)]),
        listOf([olives.withAvailable(false)]),
      ),
      (
        'a switch refused is put back, with the reason',
        const Left<Failure, List<MenuOption>>(ServerFailure('Refusé')),
        listOf([olives]).copyWith(actionFailure: 'Refusé'),
      ),
    ]) {
      blocTest<MenuOptionsBloc, MenuListState<MenuOption>>(
        what,
        setUp: () => when(
          () => saveOption((
            restaurantId: 4,
            id: 1,
            name: null,
            isAvailable: false,
          )),
        ).thenAnswer((_) async => answer),
        build: build,
        seed: () => listOf([olives]),
        act: (bloc) => bloc.add(const SwitchMenuRowEvent(1, false)),
        expect: () => [
          listOf([olives.withAvailable(false)], isSaving: true),
          after,
        ],
      );
    }
  });
}
