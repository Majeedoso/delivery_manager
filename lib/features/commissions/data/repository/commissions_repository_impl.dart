import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/commissions/data/datasource/commissions_remote_data_source.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/domain/repository/base_commissions_repository.dart';

class CommissionsRepositoryImpl
    implements BaseCommissionsRepository {
  final BaseCommissionsRemoteDataSource remoteDataSource;

  CommissionsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CommissionsPage>> getCommissions(
    CommissionsQuery query,
  ) => _guard(() => remoteDataSource.getCommissions(query));

  @override
  Future<Either<Failure, Commission>> setCommission(
    CommissionChange change,
  ) => _guard(() => remoteDataSource.setCommission(change));

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (error) {
      return Left(_failureOf(error));
    }
  }

  static Failure _failureOf(Object error) => switch (error) {
    ServerException(:final message, :final errorCode) => ServerFailure(
      message,
      errorCode: errorCode,
    ),
    NetworkException(:final message) => NetworkFailure(message),
    _ => ServerFailure(error.toString()),
  };
}
