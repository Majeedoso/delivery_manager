import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/domain/repository/base_kinds_repository.dart';

/// Every kind of place, the hidden ones too, in the home's order.
class GetKindsUseCase extends BaseUseCase<List<Kind>, NoParameters> {
  final BaseKindsRepository repository;

  GetKindsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Kind>>> call(NoParameters parameters) =>
      repository.getKinds();
}

/// Adds a kind, or changes one.
class SaveKindUseCase extends BaseUseCase<List<Kind>, KindDraft> {
  final BaseKindsRepository repository;

  SaveKindUseCase(this.repository);

  @override
  Future<Either<Failure, List<Kind>>> call(KindDraft parameters) =>
      repository.saveKind(parameters);
}

/// Sets the kinds' order on the home: all their ids.
class OrderKindsUseCase extends BaseUseCase<List<Kind>, List<int>> {
  final BaseKindsRepository repository;

  OrderKindsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Kind>>> call(List<int> parameters) =>
      repository.orderKinds(parameters);
}

/// Gives a restaurant or a shop its kind.
class SetPlaceKindUseCase extends BaseUseCase<void, PlaceKind> {
  final BaseKindsRepository repository;

  SetPlaceKindUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(PlaceKind parameters) =>
      repository.setPlaceKind(
        restaurantId: parameters.restaurantId,
        kindId: parameters.kindId,
      );
}
