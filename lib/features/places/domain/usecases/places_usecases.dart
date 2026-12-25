import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/domain/repository/base_places_repository.dart';

/// A page of the restaurants and stores, the hidden ones first.
class GetPlacesUseCase extends BaseUseCase<PlacesPage, PlacesQuery> {
  final BasePlacesRepository repository;

  GetPlacesUseCase(this.repository);

  @override
  Future<Either<Failure, PlacesPage>> call(PlacesQuery parameters) =>
      repository.getPlaces(parameters);
}

/// A place hidden from customers or shown again.
class SetPlaceVisibilityUseCase
    extends BaseUseCase<Place, PlaceVisibilityChange> {
  final BasePlacesRepository repository;

  SetPlaceVisibilityUseCase(this.repository);

  @override
  Future<Either<Failure, Place>> call(PlaceVisibilityChange parameters) =>
      repository.setVisibility(parameters);
}
