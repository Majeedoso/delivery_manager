import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/data/datasource/menu_remote_data_source.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/repository/base_menu_repository.dart';

class MenuRepositoryImpl implements BaseMenuRepository {
  final BaseMenuRemoteDataSource remoteDataSource;

  MenuRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<MenuCategory>>> getCategories(int restaurantId) =>
      _guard(() => remoteDataSource.getCategories(restaurantId));

  @override
  Future<Either<Failure, MenuCategory>> saveCategory(CategoryDraft draft) =>
      _guard(() => remoteDataSource.saveCategory(draft));

  @override
  Future<Either<Failure, Unit>> deleteCategory(MenuRef category) =>
      _done(() => remoteDataSource.deleteCategory(category));

  @override
  Future<Either<Failure, Unit>> orderCategories(MenuOrder order) =>
      _done(() => remoteDataSource.orderCategories(order));

  @override
  Future<Either<Failure, List<MenuItem>>> getDishes(MenuRef category) =>
      _guard(() => remoteDataSource.getDishes(category));

  @override
  Future<Either<Failure, ProductsPage>> getProducts(ProductsQuery query) =>
      _guard(() => remoteDataSource.getProducts(query));

  @override
  Future<Either<Failure, MenuItem>> saveItem(MenuItemDraft draft) =>
      _guard(() => remoteDataSource.saveItem(draft));

  @override
  Future<Either<Failure, Unit>> tickOptions(DishTicks ticks) =>
      _done(() => remoteDataSource.tickOptions(ticks));

  @override
  Future<Either<Failure, Unit>> deleteItem(MenuRef item) =>
      _done(() => remoteDataSource.deleteItem(item));

  @override
  Future<Either<Failure, Unit>> orderDishes(MenuOrder order) =>
      _done(() => remoteDataSource.orderDishes(order));

  @override
  Future<Either<Failure, List<MenuOption>>> getOptions(int restaurantId) =>
      _guard(() => remoteDataSource.getOptions(restaurantId));

  @override
  Future<Either<Failure, List<MenuOption>>> saveOption(OptionDraft draft) =>
      _guard(() => remoteDataSource.saveOption(draft));

  @override
  Future<Either<Failure, List<MenuOption>>> deleteOption(MenuRef option) =>
      _guard(() => remoteDataSource.deleteOption(option));

  @override
  Future<Either<Failure, List<MenuOption>>> orderOptions(MenuOrder order) =>
      _guard(() => remoteDataSource.orderOptions(order));

  /// A change that answers nothing but that it is done.
  static Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      _guard(() async {
        await call();
        return unit;
      });

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, errorCode: e.errorCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }
}
