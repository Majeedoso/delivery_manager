import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';

abstract class BaseDeliveryFeeSessionsRepository {
  Future<Either<Failure, List<DeliveryFeeSession>>> getSessions();

  /// Saves the whole week; the slots the server kept come back.
  Future<Either<Failure, List<DeliveryFeeSession>>> saveSessions(
    List<DeliveryFeeSession> week,
  );
}
