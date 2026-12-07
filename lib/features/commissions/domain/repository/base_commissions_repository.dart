import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';

abstract class BaseCommissionsRepository {
  Future<Either<Failure, CommissionsPage>> getCommissions(
    CommissionsQuery query,
  );

  Future<Either<Failure, Commission>> setCommission(
    CommissionChange change,
  );
}
