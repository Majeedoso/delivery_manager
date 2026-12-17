import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/repository/base_delivery_fee_sessions_repository.dart';

/// The week of slots of the delivery fee by hour.
class GetDeliveryFeeSessionsUseCase
    extends BaseUseCase<List<DeliveryFeeSession>, NoParameters> {
  final BaseDeliveryFeeSessionsRepository repository;

  GetDeliveryFeeSessionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<DeliveryFeeSession>>> call(
    NoParameters parameters,
  ) => repository.getSessions();
}

/// The whole week saved, in place of the one the server had.
class SaveDeliveryFeeSessionsUseCase
    extends BaseUseCase<List<DeliveryFeeSession>, List<DeliveryFeeSession>> {
  final BaseDeliveryFeeSessionsRepository repository;

  SaveDeliveryFeeSessionsUseCase(this.repository);

  @override
  Future<Either<Failure, List<DeliveryFeeSession>>> call(
    List<DeliveryFeeSession> parameters,
  ) => repository.saveSessions(parameters);
}
