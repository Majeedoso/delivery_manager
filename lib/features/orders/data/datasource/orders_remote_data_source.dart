import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/orders/data/models/manager_order_model.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:dio/dio.dart';

abstract class BaseOrdersRemoteDataSource {
  Future<OrdersPageModel> getOrders(OrdersQuery query);

  Future<OrderDetailsModel> getOrderDetails(int id);
}

/// Every order on the platform, on the server's `/manager/orders`; one whole
/// at `/manager/orders/{id}`.
class OrdersRemoteDataSource implements BaseOrdersRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  OrdersRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<OrdersPageModel> getOrders(OrdersQuery query) async {
    // A local day: the server counts it on the local clock
    String day(DateTime date) => date.toIso8601String().split('T')[0];
    try {
      final response = await dio.get(
        ApiConstance.managerOrdersPath,
        queryParameters: {
          'page': query.page,
          'per_page': 10,
          if (query.group != OrderGroup.all) 'status_group': query.group.name,
          if (query.from case final from?) 'date_from': day(from),
          if (query.to case final to?) 'date_to': day(to),
          'coupon_id': ?query.couponId,
          'campaign_id': ?query.campaignId,
        },
      );
      return OrdersPageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get the orders');
    }
  }

  @override
  Future<OrderDetailsModel> getOrderDetails(int id) async {
    try {
      final response = await dio.get(ApiConstance.managerOrderPath(id));
      return OrderDetailsModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get order $id');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('OrdersRemoteDataSource: $request failed', error: error);
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
