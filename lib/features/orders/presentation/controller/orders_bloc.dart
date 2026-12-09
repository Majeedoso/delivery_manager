import 'package:delivery_manager/features/orders/domain/usecases/orders_usecases.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every order on the platform (the owner's ask, 2026-12-09): a list of a
/// group and some days, 10 at a time as it is scrolled, and one order whole
/// with its timeline. Each page holds its own bloc.
class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final GetOrdersUseCase getOrders;
  final GetOrderDetailsUseCase getOrderDetails;

  /// Counts the first pages asked for: an answer to an older filter,
  /// arriving late, is dropped.
  int _listRequest = 0;

  OrdersBloc({required this.getOrders, required this.getOrderDetails})
    : super(const OrdersState()) {
    on<LoadOrdersEvent>(_onLoad);
    on<LoadMoreOrdersEvent>(_onLoadMore);
    on<LoadOrderDetailsEvent>(_onLoadDetails);
    on<ClearOrdersFailureEvent>(
      (event, emit) => emit(state.copyWith(clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(LoadOrdersEvent event, Emitter<OrdersState> emit) async {
    final request = ++_listRequest;
    emit(
      state.copyWith(
        query: event.query,
        status: OrdersStatus.loading,
        isLoadingMore: false,
        clearErrorMessage: true,
      ),
    );

    final result = await getOrders(event.query);
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrdersStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: OrdersStatus.loaded,
          orders: page.orders,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreOrdersEvent event,
    Emitter<OrdersState> emit,
  ) async {
    if (state.status != OrdersStatus.loaded ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    final request = _listRequest;
    final next = state.query.nextPage();
    emit(state.copyWith(isLoadingMore: true));

    final result = await getOrders(next);
    // Another filter was chosen meanwhile: its own first page is on its way
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, actionFailure: failure.message),
      ),
      (page) {
        // An order placed meanwhile pushed the last ones onto this page
        final shown = {for (final order in state.orders) order.id};
        emit(
          state.copyWith(
            query: next,
            orders: [
              ...state.orders,
              ...page.orders.where((order) => !shown.contains(order.id)),
            ],
            hasMore: page.hasMore,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onLoadDetails(
    LoadOrderDetailsEvent event,
    Emitter<OrdersState> emit,
  ) async {
    emit(
      state.copyWith(
        detailsStatus: OrdersStatus.loading,
        clearDetailsError: true,
      ),
    );
    final result = await getOrderDetails(event.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          detailsStatus: OrdersStatus.error,
          detailsError: failure.message,
        ),
      ),
      (details) => emit(
        state.copyWith(detailsStatus: OrdersStatus.loaded, details: details),
      ),
    );
  }
}
