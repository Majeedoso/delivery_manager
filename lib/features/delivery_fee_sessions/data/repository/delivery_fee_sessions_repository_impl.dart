import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/data/datasource/delivery_fee_sessions_remote_data_source.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/repository/base_delivery_fee_sessions_repository.dart';

class DeliveryFeeSessionsRepositoryImpl
    implements BaseDeliveryFeeSessionsRepository {
  final BaseDeliveryFeeSessionsRemoteDataSource remoteDataSource;

  DeliveryFeeSessionsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<DeliveryFeeSession>>> getSessions() =>
      _guard(remoteDataSource.getSessions);

  @override
  Future<Either<Failure, List<DeliveryFeeSession>>> saveSessions(
    List<DeliveryFeeSession> week,
  ) => _guard(() => remoteDataSource.saveSessions(week));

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
