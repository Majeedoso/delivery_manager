import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';

abstract class BaseMenuRepository {
  Future<Either<Failure, List<MenuCategory>>> getCategories(int restaurantId);

  Future<Either<Failure, MenuCategory>> saveCategory(CategoryDraft draft);

  Future<Either<Failure, Unit>> deleteCategory(MenuRef category);

  Future<Either<Failure, Unit>> orderCategories(MenuOrder order);

  Future<Either<Failure, List<MenuItem>>> getDishes(MenuRef category);

  Future<Either<Failure, ProductsPage>> getProducts(ProductsQuery query);

  Future<Either<Failure, MenuItem>> saveItem(MenuItemDraft draft);

  Future<Either<Failure, Unit>> tickOptions(DishTicks ticks);

  Future<Either<Failure, Unit>> deleteItem(MenuRef item);

  Future<Either<Failure, Unit>> orderDishes(MenuOrder order);

  Future<Either<Failure, List<MenuOption>>> getOptions(int restaurantId);

  Future<Either<Failure, List<MenuOption>>> saveOption(OptionDraft draft);

  Future<Either<Failure, List<MenuOption>>> deleteOption(MenuRef option);

  Future<Either<Failure, List<MenuOption>>> orderOptions(MenuOrder order);
}
