import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/domain/repository/base_orders_repository.dart';

/// A page of every order of a group and some days, the newest first.
class GetOrdersUseCase extends BaseUseCase<OrdersPage, OrdersQuery> {
  final BaseOrdersRepository repository;

  GetOrdersUseCase(this.repository);

  @override
  Future<Either<Failure, OrdersPage>> call(OrdersQuery parameters) =>
      repository.getOrders(parameters);
}

/// One order, whole, with its timeline.
class GetOrderDetailsUseCase extends BaseUseCase<OrderDetails, int> {
  final BaseOrdersRepository repository;

  GetOrderDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, OrderDetails>> call(int parameters) =>
      repository.getOrderDetails(parameters);
}
