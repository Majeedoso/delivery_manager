import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';

/// Each call answers the rain page as it then stands.
abstract class BaseRainFeeRepository {
  Future<Either<Failure, RainFee>> getRainFee();

  Future<Either<Failure, RainFee>> saveLevels(List<RainFeeLevel> levels);

  Future<Either<Failure, RainFee>> forceRain({
    required double mmPerHour,
    required int hours,
  });

  Future<Either<Failure, RainFee>> stopRain();
}
