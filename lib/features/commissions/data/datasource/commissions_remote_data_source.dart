import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/commissions/data/models/commission_model.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:dio/dio.dart';

abstract class BaseCommissionsRemoteDataSource {
  Future<CommissionsPageModel> getCommissions(CommissionsQuery query);

  Future<CommissionModel> setCommission(CommissionChange change);
}

/// Each restaurant's and each driver's commission, on the server's
/// `/manager/restaurant-commissions` and `/manager/driver-commissions`, set
/// at `/manager/restaurants/{id}/commission` and
/// `/manager/drivers/{id}/commission`; the drivers' weight limits on
/// `/manager/driver-weight-limits`, set at `/manager/drivers/{id}/weight-limit`.
class CommissionsRemoteDataSource implements BaseCommissionsRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  CommissionsRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<CommissionsPageModel> getCommissions(CommissionsQuery query) async {
    try {
      final response = await dio.get(
        switch (query.party) {
          CommissionParty.restaurants =>
            ApiConstance.managerRestaurantCommissionsPath,
          CommissionParty.drivers => ApiConstance.managerDriverCommissionsPath,
          CommissionParty.driverWeights =>
            ApiConstance.managerDriverWeightLimitsPath,
        },
        queryParameters: {
          'page': query.page,
          'per_page': 10,
          if (query.search.isNotEmpty) 'search': query.search,
        },
      );
      return CommissionsPageModel.fromJson(
        response.data as Map<String, dynamic>,
        query.party,
      );
    } catch (e) {
      throw _failure(e, 'get the ${query.party.name} commissions');
    }
  }

  @override
  Future<CommissionModel> setCommission(CommissionChange change) async {
    try {
      final response = await dio.put(
        switch (change.party) {
          CommissionParty.restaurants =>
            ApiConstance.managerRestaurantCommissionPath(change.id),
          CommissionParty.drivers => ApiConstance.managerDriverCommissionPath(
            change.id,
          ),
          CommissionParty.driverWeights =>
            ApiConstance.managerDriverWeightLimitPath(change.id),
        },
        data: {change.party.rateKey: change.percentage},
      );
      return CommissionModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
        change.party,
      );
    } catch (e) {
      throw _failure(e, 'set a commission (${change.party.name})');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error(
      'CommissionsRemoteDataSource: $request failed',
      error: error,
    );
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
