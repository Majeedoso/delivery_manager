import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';

/// Every answer about the categories gives them all, in the manager's order.
abstract class BaseStoreCategoriesRepository {
  Future<Either<Failure, List<StoreCategory>>> getCategories();

  Future<Either<Failure, List<StoreCategory>>> saveCategory(
    StoreCategoryDraft draft,
  );

  Future<Either<Failure, List<StoreCategory>>> orderCategories(List<int> ids);

  Future<Either<Failure, List<StoreCategory>>> deleteCategory(int id);
}
