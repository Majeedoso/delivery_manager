import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/rain_fee/data/models/rain_fee_model.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:dio/dio.dart';

/// Each call answers the rain page as it then stands: a change moves the
/// zones' extras too.
abstract class BaseRainFeeRemoteDataSource {
  Future<RainFee> getRainFee();

  /// Saves every level: the server keeps these and no other.
  Future<RainFee> saveLevels(List<RainFeeLevel> levels);

  /// [mmPerHour] of rain (0: none) in every zone for [hours], in place of
  /// the forecast and of any override in force.
  Future<RainFee> forceRain({required double mmPerHour, required int hours});

  /// The forecast decides again.
  Future<RainFee> stopRain();
}

/// The delivery fee in the rain, on the server's `/manager/rain-fee`,
/// `/manager/rain-fee-levels` and `/manager/rain-override`.
class RainFeeRemoteDataSource implements BaseRainFeeRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  RainFeeRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<RainFee> getRainFee() =>
      _page(() => dio.get(ApiConstance.managerRainFeePath), 'get');

  @override
  Future<RainFee> saveLevels(List<RainFeeLevel> levels) => _page(
    () => dio.put(
      ApiConstance.managerRainFeeLevelsPath,
      data: rainFeeLevelsBody(levels),
    ),
    'save the levels of',
  );

  @override
  Future<RainFee> forceRain({required double mmPerHour, required int hours}) =>
      _page(
        () => dio.post(
          ApiConstance.managerRainOverridePath,
          data: {'mm_per_hour': mmPerHour, 'hours': hours},
        ),
        'override the forecast of',
      );

  @override
  Future<RainFee> stopRain() => _page(
    () => dio.delete(ApiConstance.managerRainOverridePath),
    'stop the override of',
  );

  Future<RainFee> _page(
    Future<Response> Function() request,
    String what,
  ) async {
    try {
      final response = await request();
      return rainFeeFromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw _failure(e, '$what the delivery fee in rain');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('RainFeeRemoteDataSource: $request failed', error: error);
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
