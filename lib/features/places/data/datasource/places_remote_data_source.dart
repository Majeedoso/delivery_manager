import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/places/data/models/place_model.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:dio/dio.dart';

abstract class BasePlacesRemoteDataSource {
  Future<PlacesPageModel> getPlaces(PlacesQuery query);

  Future<PlaceModel> setVisibility(PlaceVisibilityChange change);

  Future<void> tellOwner(OwnerMessage message);
}

/// The places on the server's `/manager/places`, hidden or shown at
/// `/manager/places/{id}/visibility`; `/tell-owner` sends their owner a
/// message.
class PlacesRemoteDataSource implements BasePlacesRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  PlacesRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<PlacesPageModel> getPlaces(PlacesQuery query) async {
    try {
      final response = await dio.get(
        ApiConstance.managerPlacesPath,
        queryParameters: {
          'page': query.page,
          'per_page': 10,
          if (query.search.isNotEmpty) 'search': query.search,
        },
      );
      return PlacesPageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get the places');
    }
  }

  @override
  Future<PlaceModel> setVisibility(PlaceVisibilityChange change) async {
    try {
      final message = change.message.trim();
      final response = await dio.put(
        ApiConstance.managerPlaceVisibilityPath(change.id),
        data: {
          'hidden': change.hidden,
          'tell_owner': change.tellOwner,
          if (change.tellOwner && message.isNotEmpty) 'message': message,
        },
      );
      return PlaceModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw _failure(e, 'set a place\'s visibility');
    }
  }

  @override
  Future<void> tellOwner(OwnerMessage message) async {
    try {
      await dio.post(
        ApiConstance.managerPlaceTellOwnerPath(message.id),
        data: {'message': message.message},
      );
    } catch (e) {
      throw _failure(e, 'tell a place\'s owner');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('PlacesRemoteDataSource: $request failed', error: error);
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
