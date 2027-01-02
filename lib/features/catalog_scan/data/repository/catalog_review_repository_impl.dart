import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_review_remote_data_source.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';

class CatalogReviewRepositoryImpl implements BaseCatalogReviewRepository {
  final CatalogReviewRemoteDataSource remoteDataSource;

  CatalogReviewRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, Rows<CatalogCheck>>> getChecks(
    ChecksQuery query,
    int page,
  ) => _guard(() => remoteDataSource.getChecks(query, page));

  @override
  Future<Either<Failure, CatalogCheck>> decide(
    int id, {
    required bool isTaken,
    List<String>? fields,
    String note = '',
  }) => _guard(
    () => remoteDataSource.decide(
      id,
      isTaken: isTaken,
      fields: fields,
      note: note,
    ),
  );

  @override
  Future<Either<Failure, Rows<PastVisit>>> getVisits(int page) =>
      _guard(() => remoteDataSource.getVisits(page));

  @override
  Future<Either<Failure, CatalogProgress>> getProgress() =>
      _guard(remoteDataSource.getProgress);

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
