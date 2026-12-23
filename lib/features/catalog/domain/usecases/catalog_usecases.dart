import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/domain/repository/base_catalog_repository.dart';

/// A page of the shops' catalog.
class GetCatalogUseCase extends BaseUseCase<CatalogPage, CatalogQuery> {
  final BaseCatalogRepository repository;

  GetCatalogUseCase(this.repository);

  @override
  Future<Either<Failure, CatalogPage>> call(CatalogQuery parameters) =>
      repository.getProducts(parameters);
}

/// Adds a product to the catalog, or edits one.
class SaveCatalogProductUseCase
    extends BaseUseCase<CatalogProduct, CatalogDraft> {
  final BaseCatalogRepository repository;

  SaveCatalogProductUseCase(this.repository);

  @override
  Future<Either<Failure, CatalogProduct>> call(CatalogDraft parameters) =>
      repository.saveProduct(parameters);
}
