import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/store_categories/data/datasource/store_categories_remote_data_source.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/domain/repository/base_store_categories_repository.dart';

class StoreCategoriesRepositoryImpl implements BaseStoreCategoriesRepository {
  final BaseStoreCategoriesRemoteDataSource remoteDataSource;

  StoreCategoriesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<StoreCategory>>> getCategories() =>
      _guard(remoteDataSource.getCategories);

  @override
  Future<Either<Failure, List<StoreCategory>>> saveCategory(
    StoreCategoryDraft draft,
  ) => _guard(() => remoteDataSource.saveCategory(draft));

  @override
  Future<Either<Failure, List<StoreCategory>>> orderCategories(
    List<int> ids,
  ) => _guard(() => remoteDataSource.orderCategories(ids));

  @override
  Future<Either<Failure, List<StoreCategory>>> deleteCategory(int id) =>
      _guard(() => remoteDataSource.deleteCategory(id));

  static Future<Either<Failure, List<StoreCategory>>> _guard(
    Future<List<StoreCategory>> Function() call,
  ) async {
    try {
      return Right(await call());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, errorCode: e.errorCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }
}
