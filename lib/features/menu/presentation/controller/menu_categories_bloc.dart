import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';

/// The categories of a restaurant's menu.
class MenuCategoriesBloc extends MenuListBloc<MenuCategory> {
  final int restaurantId;
  final GetMenuCategoriesUseCase getCategories;
  final SaveMenuCategoryUseCase saveCategory;
  final DeleteMenuCategoryUseCase deleteCategory;
  final OrderMenuCategoriesUseCase orderCategories;

  MenuCategoriesBloc({
    required this.restaurantId,
    required this.getCategories,
    required this.saveCategory,
    required this.deleteCategory,
    required this.orderCategories,
  }) {
    on<SaveCategoryEvent>(
      (event, emit) => change(emit, () => saveCategory(event.draft)),
    );
    on<SwitchMenuRowEvent>(
      (event, emit) => change(
        emit,
        () => saveCategory(
          CategoryDraft(
            restaurantId: restaurantId,
            id: event.id,
            isShown: event.isOn,
          ),
        ),
        meanwhile: [
          for (final category in state.rows)
            category.id == event.id ? category.withShown(event.isOn) : category,
        ],
      ),
    );
  }

  @override
  Future<Either<Failure, List<MenuCategory>>> read() =>
      getCategories(restaurantId);

  @override
  Future<Either<Failure, Object>> order(List<int> ids) =>
      orderCategories(MenuOrder(restaurantId: restaurantId, ids: ids));

  @override
  Future<Either<Failure, Object>> delete(int id) =>
      deleteCategory((restaurantId: restaurantId, id: id));
}
