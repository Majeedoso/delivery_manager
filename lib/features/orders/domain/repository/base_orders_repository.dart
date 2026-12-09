import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';

abstract class BaseOrdersRepository {
  Future<Either<Failure, OrdersPage>> getOrders(OrdersQuery query);

  Future<Either<Failure, OrderDetails>> getOrderDetails(int id);
}
