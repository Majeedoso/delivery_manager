import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/repository/base_rain_fee_repository.dart';
import 'package:equatable/equatable.dart';

/// The rain page: the switch, the levels, the override, each zone now.
class GetRainFeeUseCase extends BaseUseCase<RainFee, NoParameters> {
  final BaseRainFeeRepository repository;

  GetRainFeeUseCase(this.repository);

  @override
  Future<Either<Failure, RainFee>> call(NoParameters parameters) =>
      repository.getRainFee();
}

/// Every level saved, in place of the ones the server had.
class SaveRainFeeLevelsUseCase
    extends BaseUseCase<RainFee, List<RainFeeLevel>> {
  final BaseRainFeeRepository repository;

  SaveRainFeeLevelsUseCase(this.repository);

  @override
  Future<Either<Failure, RainFee>> call(List<RainFeeLevel> parameters) =>
      repository.saveLevels(parameters);
}

/// So much rain (0: none) in every zone for a few hours, over the forecast.
class ForceRainParameters extends Equatable {
  final double mmPerHour;
  final int hours;

  const ForceRainParameters({required this.mmPerHour, required this.hours});

  @override
  List<Object?> get props => [mmPerHour, hours];
}

class ForceRainUseCase extends BaseUseCase<RainFee, ForceRainParameters> {
  final BaseRainFeeRepository repository;

  ForceRainUseCase(this.repository);

  @override
  Future<Either<Failure, RainFee>> call(ForceRainParameters parameters) =>
      repository.forceRain(
        mmPerHour: parameters.mmPerHour,
        hours: parameters.hours,
      );
}

/// The override ended: the forecast decides again.
class StopRainUseCase extends BaseUseCase<RainFee, NoParameters> {
  final BaseRainFeeRepository repository;

  StopRainUseCase(this.repository);

  @override
  Future<Either<Failure, RainFee>> call(NoParameters parameters) =>
      repository.stopRain();
}
