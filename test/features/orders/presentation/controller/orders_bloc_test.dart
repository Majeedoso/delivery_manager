import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/orders/data/models/manager_order_model.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';

/// The Orders pages' state: a group's orders of some days, the next page as
/// the list is scrolled (each order once, whatever was placed meanwhile), an
/// answer to an older filter dropped, a next page that fails said while the
/// list stays; and one order, whole.
void main() {
  late MockGetOrdersUseCase getOrders;
  late MockGetOrderDetailsUseCase getOrderDetails;

  ManagerOrder order(int id) => ManagerOrderModel.fromJson(
    managerOrderJson(id: id, number: 'FHK$id'),
  );

  final today = OrdersQuery(
    from: DateTime(2026, 9, 30),
    to: DateTime(2026, 9, 30),
  );
  final cancelled = OrdersQuery(
    group: OrderGroup.cancelled,
    from: DateTime(2026, 9, 30),
    to: DateTime(2026, 9, 30),
  );
  final firstTen = [for (var id = 50; id > 40; id--) order(id)];
  final details = OrderDetailsModel.fromJson(
    orderDetailsJson()['data'] as Map<String, dynamic>,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getOrders = MockGetOrdersUseCase();
    getOrderDetails = MockGetOrderDetailsUseCase();
    when(() => getOrders(today)).thenAnswer(
      (_) async =>
          Right(OrdersPage(orders: firstTen, currentPage: 1, hasMore: true)),
    );
  });

  OrdersBloc build() =>
      OrdersBloc(getOrders: getOrders, getOrderDetails: getOrderDetails);

  final firstPage = OrdersState(
    query: today,
    status: OrdersStatus.loaded,
    orders: firstTen,
    hasMore: true,
  );

  group('the list', () {
    blocTest<OrdersBloc, OrdersState>(
      'reads the first page of the orders asked for',
      build: build,
      act: (bloc) => bloc.add(LoadOrdersEvent(today)),
      expect: () => [OrdersState(query: today), firstPage],
    );

    blocTest<OrdersBloc, OrdersState>(
      'another filter reads its own first page again',
      setUp: () => when(() => getOrders(cancelled)).thenAnswer(
        (_) async => Right(
          OrdersPage(orders: [order(7)], currentPage: 1, hasMore: false),
        ),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(LoadOrdersEvent(cancelled)),
      expect: () => [
        firstPage.copyWith(query: cancelled, status: OrdersStatus.loading),
        OrdersState(
          query: cancelled,
          status: OrdersStatus.loaded,
          orders: [order(7)],
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'the next page is added under it, each order once',
      setUp: () => when(() => getOrders(today.nextPage())).thenAnswer(
        // Two orders placed meanwhile pushed 42 and 41 onto the second page
        (_) async => Right(
          OrdersPage(
            orders: [order(42), order(41), order(40), order(39)],
            currentPage: 2,
            hasMore: false,
          ),
        ),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadMoreOrdersEvent()),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(
          query: today.nextPage(),
          orders: [...firstTen, order(40), order(39)],
          hasMore: false,
        ),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'nothing more is asked while a page is on its way',
      build: build,
      seed: () => firstPage.copyWith(isLoadingMore: true),
      act: (bloc) => bloc.add(const LoadMoreOrdersEvent()),
      expect: () => <OrdersState>[],
      verify: (_) => verifyNever(() => getOrders(today.nextPage())),
    );

    blocTest<OrdersBloc, OrdersState>(
      'nothing more is asked after the last page',
      build: build,
      seed: () => firstPage.copyWith(hasMore: false),
      act: (bloc) => bloc.add(const LoadMoreOrdersEvent()),
      expect: () => <OrdersState>[],
      verify: (_) => verifyNever(() => getOrders(today.nextPage())),
    );

    blocTest<OrdersBloc, OrdersState>(
      'a next page that fails is said, and the list stays',
      setUp: () => when(() => getOrders(today.nextPage())).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) async {
        bloc.add(const LoadMoreOrdersEvent());
        await pumpEventQueue();
        bloc.add(const ClearOrdersFailureEvent());
      },
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(actionFailure: 'Network connection error'),
        firstPage,
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'a first page that fails says why',
      setUp: () => when(() => getOrders(today)).thenAnswer(
        (_) async => const Left(ServerFailure('Server error occurred')),
      ),
      build: build,
      act: (bloc) => bloc.add(LoadOrdersEvent(today)),
      expect: () => [
        OrdersState(query: today),
        OrdersState(
          query: today,
          status: OrdersStatus.error,
          errorMessage: 'Server error occurred',
        ),
      ],
    );

    test('an answer to an older filter, arriving late, is dropped', () async {
      final slow = Completer<Either<Failure, OrdersPage>>();
      when(() => getOrders(today)).thenAnswer((_) => slow.future);
      when(() => getOrders(cancelled)).thenAnswer(
        (_) async => Right(
          OrdersPage(orders: [order(7)], currentPage: 1, hasMore: false),
        ),
      );
      final bloc = build()
        ..add(LoadOrdersEvent(today))
        ..add(LoadOrdersEvent(cancelled));
      await pumpEventQueue();

      slow.complete(
        Right(OrdersPage(orders: firstTen, currentPage: 1, hasMore: true)),
      );
      await pumpEventQueue();

      expect(bloc.state.query, cancelled);
      expect(bloc.state.orders, [order(7)]);
      await bloc.close();
    });

    test('a next page of an older filter is dropped', () async {
      final slow = Completer<Either<Failure, OrdersPage>>();
      when(() => getOrders(today.nextPage())).thenAnswer((_) => slow.future);
      when(() => getOrders(cancelled)).thenAnswer(
        (_) async => Right(
          OrdersPage(orders: [order(7)], currentPage: 1, hasMore: false),
        ),
      );
      final bloc = build()..emit(firstPage);
      bloc
        ..add(const LoadMoreOrdersEvent())
        ..add(LoadOrdersEvent(cancelled));
      await pumpEventQueue();

      slow.complete(
        Right(OrdersPage(orders: [order(3)], currentPage: 2, hasMore: false)),
      );
      await pumpEventQueue();

      expect(bloc.state.orders, [order(7)]);
      await bloc.close();
    });
  });

  group('an order, whole', () {
    blocTest<OrdersBloc, OrdersState>(
      'is read with its timeline',
      setUp: () => when(
        () => getOrderDetails(41),
      ).thenAnswer((_) async => Right(details)),
      build: build,
      act: (bloc) => bloc.add(const LoadOrderDetailsEvent(41)),
      expect: () => [
        const OrdersState(),
        OrdersState(detailsStatus: OrdersStatus.loaded, details: details),
      ],
    );

    blocTest<OrdersBloc, OrdersState>(
      'one that cannot be read says why, and is read again',
      setUp: () {
        var calls = 0;
        when(() => getOrderDetails(41)).thenAnswer(
          (_) async => calls++ == 0
              ? const Left(NetworkFailure('Network connection error'))
              : Right(details),
        );
      },
      build: build,
      act: (bloc) async {
        bloc.add(const LoadOrderDetailsEvent(41));
        await pumpEventQueue();
        bloc.add(const LoadOrderDetailsEvent(41));
      },
      expect: () => [
        const OrdersState(),
        const OrdersState(
          detailsStatus: OrdersStatus.error,
          detailsError: 'Network connection error',
        ),
        const OrdersState(),
        OrdersState(detailsStatus: OrdersStatus.loaded, details: details),
      ],
    );
  });
}
