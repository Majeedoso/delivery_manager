import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/orders/data/datasource/orders_remote_data_source.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/domain/repository/base_orders_repository.dart';

class OrdersRepositoryImpl implements BaseOrdersRepository {
  final BaseOrdersRemoteDataSource remoteDataSource;

  OrdersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, OrdersPage>> getOrders(OrdersQuery query) =>
      _guard(() => remoteDataSource.getOrders(query));

  @override
  Future<Either<Failure, OrderDetails>> getOrderDetails(int id) =>
      _guard(() => remoteDataSource.getOrderDetails(id));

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
