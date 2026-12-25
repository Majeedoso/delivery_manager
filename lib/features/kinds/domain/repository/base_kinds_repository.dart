import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';

/// Every answer about the kinds gives them all, in the home's order.
abstract class BaseKindsRepository {
  Future<Either<Failure, List<Kind>>> getKinds();

  Future<Either<Failure, List<Kind>>> saveKind(KindDraft draft);

  Future<Either<Failure, List<Kind>>> orderKinds(List<int> ids);

  Future<Either<Failure, void>> setPlaceKind({
    required int restaurantId,
    required int kindId,
  });
}
