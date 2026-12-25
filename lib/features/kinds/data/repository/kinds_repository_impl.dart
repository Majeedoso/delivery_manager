import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/kinds/data/datasource/kinds_remote_data_source.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/domain/repository/base_kinds_repository.dart';

class KindsRepositoryImpl implements BaseKindsRepository {
  final BaseKindsRemoteDataSource remoteDataSource;

  KindsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Kind>>> getKinds() =>
      _guard(remoteDataSource.getKinds);

  @override
  Future<Either<Failure, List<Kind>>> saveKind(KindDraft draft) =>
      _guard(() => remoteDataSource.saveKind(draft));

  @override
  Future<Either<Failure, List<Kind>>> orderKinds(List<int> ids) =>
      _guard(() => remoteDataSource.orderKinds(ids));

  @override
  Future<Either<Failure, void>> setPlaceKind({
    required int restaurantId,
    required int kindId,
  }) => _guard(
    () => remoteDataSource.setPlaceKind(
      restaurantId: restaurantId,
      kindId: kindId,
    ),
  );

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
