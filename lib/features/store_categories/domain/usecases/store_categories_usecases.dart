import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/domain/repository/base_store_categories_repository.dart';

/// Every category of the shops' products, in the manager's order.
class GetStoreCategoriesUseCase
    extends BaseUseCase<List<StoreCategory>, NoParameters> {
  final BaseStoreCategoriesRepository repository;

  GetStoreCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<StoreCategory>>> call(NoParameters parameters) =>
      repository.getCategories();
}

/// Adds a category, or edits one.
class SaveStoreCategoryUseCase
    extends BaseUseCase<List<StoreCategory>, StoreCategoryDraft> {
  final BaseStoreCategoriesRepository repository;

  SaveStoreCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<StoreCategory>>> call(
    StoreCategoryDraft parameters,
  ) => repository.saveCategory(parameters);
}

/// Sets the categories' order: all their ids.
class OrderStoreCategoriesUseCase
    extends BaseUseCase<List<StoreCategory>, List<int>> {
  final BaseStoreCategoriesRepository repository;

  OrderStoreCategoriesUseCase(this.repository);

  @override
  Future<Either<Failure, List<StoreCategory>>> call(List<int> parameters) =>
      repository.orderCategories(parameters);
}

/// Deletes a category, by its id; the server refuses one still in use.
class DeleteStoreCategoryUseCase
    extends BaseUseCase<List<StoreCategory>, int> {
  final BaseStoreCategoriesRepository repository;

  DeleteStoreCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<StoreCategory>>> call(int parameters) =>
      repository.deleteCategory(parameters);
}
