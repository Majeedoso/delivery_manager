import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/domain/repository/base_commissions_repository.dart';

/// A page of the restaurants or drivers by name, each with their commission.
class GetCommissionsUseCase
    extends BaseUseCase<CommissionsPage, CommissionsQuery> {
  final BaseCommissionsRepository repository;

  GetCommissionsUseCase(this.repository);

  @override
  Future<Either<Failure, CommissionsPage>> call(CommissionsQuery parameters) =>
      repository.getCommissions(parameters);
}

/// A restaurant's or a driver's own rate set, or taken away (the global one
/// again).
class SetCommissionUseCase extends BaseUseCase<Commission, CommissionChange> {
  final BaseCommissionsRepository repository;

  SetCommissionUseCase(this.repository);

  @override
  Future<Either<Failure, Commission>> call(CommissionChange parameters) =>
      repository.setCommission(parameters);
}
