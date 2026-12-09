import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:equatable/equatable.dart';

enum OrdersStatus { loading, loaded, error }

class OrdersState extends Equatable {
  /// The orders asked for, and the last page read.
  final OrdersQuery query;
  final OrdersStatus status;

  /// The newest placed first, each once.
  final List<ManagerOrder> orders;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the list could not be read.
  final String? errorMessage;

  /// Why a next page failed: the list stays, and the page says it once.
  final String? actionFailure;

  /// The order the details page shows.
  final OrdersStatus detailsStatus;
  final OrderDetails? details;
  final String? detailsError;

  const OrdersState({
    this.query = const OrdersQuery(),
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.actionFailure,
    this.detailsStatus = OrdersStatus.loading,
    this.details,
    this.detailsError,
  });

  OrdersState copyWith({
    OrdersQuery? query,
    OrdersStatus? status,
    List<ManagerOrder>? orders,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionFailure,
    bool clearActionFailure = false,
    OrdersStatus? detailsStatus,
    OrderDetails? details,
    String? detailsError,
    bool clearDetailsError = false,
  }) => OrdersState(
    query: query ?? this.query,
    status: status ?? this.status,
    orders: orders ?? this.orders,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    details: details ?? this.details,
    detailsError: clearDetailsError ? null : detailsError ?? this.detailsError,
  );

  @override
  List<Object?> get props => [
    query,
    status,
    orders,
    hasMore,
    isLoadingMore,
    errorMessage,
    actionFailure,
    detailsStatus,
    details,
    detailsError,
  ];
}
