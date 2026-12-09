import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the first page of the orders [query] asks for: on opening, a new
/// filter, a pull, a retry.
class LoadOrdersEvent extends OrdersEvent {
  final OrdersQuery query;

  const LoadOrdersEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// Reads the next page as the list is scrolled.
class LoadMoreOrdersEvent extends OrdersEvent {
  const LoadMoreOrdersEvent();
}

/// Reads one order, whole, with its timeline.
class LoadOrderDetailsEvent extends OrdersEvent {
  final int id;

  const LoadOrderDetailsEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// The page said why a next page failed.
class ClearOrdersFailureEvent extends OrdersEvent {
  const ClearOrdersFailureEvent();
}
