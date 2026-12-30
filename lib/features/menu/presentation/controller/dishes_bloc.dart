import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The dishes of one category of a restaurant's menu.
class DishesBloc extends MenuListBloc<MenuItem> {
  final MenuRef category;
  final GetDishesUseCase getDishes;
  final SaveMenuItemUseCase saveItem;
  final TickDishOptionsUseCase tickOptions;
  final DeleteMenuItemUseCase deleteItem;
  final OrderDishesUseCase orderDishes;

  DishesBloc({
    required this.category,
    required this.getDishes,
    required this.saveItem,
    required this.tickOptions,
    required this.deleteItem,
    required this.orderDishes,
  }) {
    on<SaveDishEvent>(_onSave);
    on<SwitchMenuRowEvent>(
      (event, emit) => change(
        emit,
        () => saveItem(
          MenuItemDraft(
            restaurantId: category.restaurantId,
            id: event.id,
            isAvailable: event.isOn,
          ),
        ),
        meanwhile: [
          for (final dish in state.rows)
            dish.id == event.id ? dish.withAvailable(event.isOn) : dish,
        ],
      ),
    );
  }

  /// The dish, then its options, which need its id. Refused, they leave the
  /// form open on the dish it now has.
  Future<void> _onSave(
    SaveDishEvent event,
    Emitter<MenuListState<MenuItem>> emit,
  ) async {
    if (state.isSaving) return;
    emit(state.copyWith(isSaving: true));

    final result = await saveItem(event.draft);
    final dish = result.fold((_) => null, (dish) => dish);
    final ticks = event.ticks;
    final ticked = dish == null || ticks == null
        ? null
        : await tickOptions(
            DishTicks(
              restaurantId: category.restaurantId,
              dishId: dish.id,
              ticks: ticks,
            ),
          );
    emit(
      state.copyWith(
        isSaving: false,
        saved: dish,
        actionFailure: (ticked ?? result).fold(
          (failure) => failure.message,
          (_) => null,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, List<MenuItem>>> read() => getDishes(category);

  @override
  Future<Either<Failure, Object>> order(List<int> ids) => orderDishes(
    MenuOrder(
      restaurantId: category.restaurantId,
      categoryId: category.id,
      ids: ids,
    ),
  );

  @override
  Future<Either<Failure, Object>> delete(int id) =>
      deleteItem((restaurantId: category.restaurantId, id: id));
}
