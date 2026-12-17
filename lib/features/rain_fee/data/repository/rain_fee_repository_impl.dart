import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/rain_fee/data/datasource/rain_fee_remote_data_source.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/repository/base_rain_fee_repository.dart';

class RainFeeRepositoryImpl implements BaseRainFeeRepository {
  final BaseRainFeeRemoteDataSource remoteDataSource;

  RainFeeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, RainFee>> getRainFee() =>
      _guard(remoteDataSource.getRainFee);

  @override
  Future<Either<Failure, RainFee>> saveLevels(List<RainFeeLevel> levels) =>
      _guard(() => remoteDataSource.saveLevels(levels));

  @override
  Future<Either<Failure, RainFee>> forceRain({
    required double mmPerHour,
    required int hours,
  }) => _guard(
    () => remoteDataSource.forceRain(mmPerHour: mmPerHour, hours: hours),
  );

  @override
  Future<Either<Failure, RainFee>> stopRain() =>
      _guard(remoteDataSource.stopRain);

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
