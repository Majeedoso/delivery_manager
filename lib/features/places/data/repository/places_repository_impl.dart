import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/places/data/datasource/places_remote_data_source.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/domain/repository/base_places_repository.dart';

class PlacesRepositoryImpl implements BasePlacesRepository {
  final BasePlacesRemoteDataSource remoteDataSource;

  PlacesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PlacesPage>> getPlaces(PlacesQuery query) =>
      _guard(() => remoteDataSource.getPlaces(query));

  @override
  Future<Either<Failure, Place>> setVisibility(PlaceVisibilityChange change) =>
      _guard(() => remoteDataSource.setVisibility(change));

  @override
  Future<Either<Failure, void>> tellOwner(OwnerMessage message) =>
      _guard(() => remoteDataSource.tellOwner(message));

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (error) {
      return Left(_failureOf(error));
    }
  }

  static Failure _failureOf(Object error) => switch (error) {
    ServerException(:final message, :final errorCode) => ServerFailure(
      message,
      errorCode: errorCode,
    ),
    NetworkException(:final message) => NetworkFailure(message),
    _ => ServerFailure(error.toString()),
  };
}
