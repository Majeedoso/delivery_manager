import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/repository/base_menu_repository.dart';

/// A restaurant's categories, all of them, in their order.
class GetMenuCategoriesUseCase extends BaseUseCase<List<MenuCategory>, int> {
  final BaseMenuRepository repository;

  GetMenuCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuCategory>>> call(int parameters) =>
      repository.getCategories(parameters);
}

/// A category added or changed.
class SaveMenuCategoryUseCase extends BaseUseCase<MenuCategory, CategoryDraft> {
  final BaseMenuRepository repository;

  SaveMenuCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, MenuCategory>> call(CategoryDraft parameters) =>
      repository.saveCategory(parameters);
}

/// A category deleted: the server keeps one that still holds dishes.
class DeleteMenuCategoryUseCase extends BaseUseCase<Unit, MenuRef> {
  final BaseMenuRepository repository;

  DeleteMenuCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(MenuRef parameters) =>
      repository.deleteCategory(parameters);
}

/// The categories in a new order.
class OrderMenuCategoriesUseCase extends BaseUseCase<Unit, MenuOrder> {
  final BaseMenuRepository repository;

  OrderMenuCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(MenuOrder parameters) =>
      repository.orderCategories(parameters);
}

/// The dishes of a category, all of them, in their order.
class GetDishesUseCase extends BaseUseCase<List<MenuItem>, MenuRef> {
  final BaseMenuRepository repository;

  GetDishesUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuItem>>> call(MenuRef parameters) =>
      repository.getDishes(parameters);
}

/// A page of a store's products, the newest first.
class GetProductsUseCase extends BaseUseCase<ProductsPage, ProductsQuery> {
  final BaseMenuRepository repository;

  GetProductsUseCase(this.repository);

  @override
  Future<Either<Failure, ProductsPage>> call(ProductsQuery parameters) =>
      repository.getProducts(parameters);
}

/// A dish or a product added or changed.
class SaveMenuItemUseCase extends BaseUseCase<MenuItem, MenuItemDraft> {
  final BaseMenuRepository repository;

  SaveMenuItemUseCase(this.repository);

  @override
  Future<Either<Failure, MenuItem>> call(MenuItemDraft parameters) =>
      repository.saveItem(parameters);
}

/// The options ticked on a dish.
class TickDishOptionsUseCase extends BaseUseCase<Unit, DishTicks> {
  final BaseMenuRepository repository;

  TickDishOptionsUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DishTicks parameters) =>
      repository.tickOptions(parameters);
}

/// A dish or a product deleted.
class DeleteMenuItemUseCase extends BaseUseCase<Unit, MenuRef> {
  final BaseMenuRepository repository;

  DeleteMenuItemUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(MenuRef parameters) =>
      repository.deleteItem(parameters);
}

/// The dishes of a category in a new order.
class OrderDishesUseCase extends BaseUseCase<Unit, MenuOrder> {
  final BaseMenuRepository repository;

  OrderDishesUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(MenuOrder parameters) =>
      repository.orderDishes(parameters);
}

/// A restaurant's options, in their order.
class GetMenuOptionsUseCase extends BaseUseCase<List<MenuOption>, int> {
  final BaseMenuRepository repository;

  GetMenuOptionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuOption>>> call(int parameters) =>
      repository.getOptions(parameters);
}

/// An option added, renamed or switched.
class SaveMenuOptionUseCase extends BaseUseCase<List<MenuOption>, OptionDraft> {
  final BaseMenuRepository repository;

  SaveMenuOptionUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuOption>>> call(OptionDraft parameters) =>
      repository.saveOption(parameters);
}

/// An option deleted, and taken off every dish.
class DeleteMenuOptionUseCase extends BaseUseCase<List<MenuOption>, MenuRef> {
  final BaseMenuRepository repository;

  DeleteMenuOptionUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuOption>>> call(MenuRef parameters) =>
      repository.deleteOption(parameters);
}

/// The options in a new order, every dish's too.
class OrderMenuOptionsUseCase extends BaseUseCase<List<MenuOption>, MenuOrder> {
  final BaseMenuRepository repository;

  OrderMenuOptionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<MenuOption>>> call(MenuOrder parameters) =>
      repository.orderOptions(parameters);
}
