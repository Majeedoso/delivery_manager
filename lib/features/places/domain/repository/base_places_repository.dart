import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';

abstract class BasePlacesRepository {
  Future<Either<Failure, PlacesPage>> getPlaces(PlacesQuery query);

  Future<Either<Failure, Place>> setVisibility(PlaceVisibilityChange change);

  Future<Either<Failure, void>> tellOwner(OwnerMessage message);
}
