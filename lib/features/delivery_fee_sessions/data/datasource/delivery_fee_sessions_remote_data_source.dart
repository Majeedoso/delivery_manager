import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/data/models/delivery_fee_session_model.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:dio/dio.dart';

abstract class BaseDeliveryFeeSessionsRemoteDataSource {
  Future<List<DeliveryFeeSession>> getSessions();

  /// Saves the whole week: the server keeps these slots and no other, and
  /// sends back what it kept.
  Future<List<DeliveryFeeSession>> saveSessions(List<DeliveryFeeSession> week);
}

/// The week of slots of the delivery fee by hour, on the server's
/// `/manager/delivery-fee-sessions`: a small set, read and saved whole.
class DeliveryFeeSessionsRemoteDataSource
    implements BaseDeliveryFeeSessionsRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  DeliveryFeeSessionsRemoteDataSource({
    required this.dio,
    LoggingService? logger,
  }) : _logger = logger ?? LoggingService();

  @override
  Future<List<DeliveryFeeSession>> getSessions() async {
    try {
      return _weekOf(
        await dio.get(ApiConstance.managerDeliveryFeeSessionsPath),
      );
    } catch (e) {
      throw _failure(e, 'get the delivery fee by hour');
    }
  }

  @override
  Future<List<DeliveryFeeSession>> saveSessions(
    List<DeliveryFeeSession> week,
  ) async {
    try {
      return _weekOf(
        await dio.put(
          ApiConstance.managerDeliveryFeeSessionsPath,
          data: deliveryFeeWeekBody(week),
        ),
      );
    } catch (e) {
      throw _failure(e, 'save the delivery fee by hour');
    }
  }

  static List<DeliveryFeeSession> _weekOf(Response response) =>
      (response.data['data']['sessions'] as List)
          .cast<Map<String, dynamic>>()
          .map(deliveryFeeSessionFromJson)
          .toList();

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error(
      'DeliveryFeeSessionsRemoteDataSource: $request failed',
      error: error,
    );
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
