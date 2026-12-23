import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/data/datasource/catalog_remote_data_source.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/domain/repository/base_catalog_repository.dart';

class CatalogRepositoryImpl implements BaseCatalogRepository {
  final BaseCatalogRemoteDataSource remoteDataSource;

  CatalogRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CatalogPage>> getProducts(CatalogQuery query) =>
      _guard(() => remoteDataSource.getProducts(query));

  @override
  Future<Either<Failure, CatalogProduct>> saveProduct(CatalogDraft draft) =>
      _guard(() => remoteDataSource.saveProduct(draft));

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
