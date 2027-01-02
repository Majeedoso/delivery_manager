import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';

/// The checks made in the shops as the server keeps them, read and decided at
/// the office, with internet.
abstract class BaseCatalogReviewRepository {
  /// The [Failure.errorCode] of a decision on a check that someone else decided
  /// since it was shown.
  static const decidedAlready = 'DECIDED_ALREADY';

  Future<Either<Failure, Rows<CatalogCheck>>> getChecks(
    ChecksQuery query,
    int page,
  );

  /// Takes the [fields] of a check that waits (all it has when none is given),
  /// or refuses it. Once: the second decision is refused.
  Future<Either<Failure, CatalogCheck>> decide(
    int id, {
    required bool isTaken,
    List<String>? fields,
    String note = '',
  });

  Future<Either<Failure, Rows<PastVisit>>> getVisits(int page);

  Future<Either<Failure, CatalogProgress>> getProgress();
}
