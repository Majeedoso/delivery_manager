import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';

abstract class BaseCatalogRepository {
  Future<Either<Failure, CatalogPage>> getProducts(CatalogQuery query);

  Future<Either<Failure, CatalogProduct>> saveProduct(CatalogDraft draft);
}
