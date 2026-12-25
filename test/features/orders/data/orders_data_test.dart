import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/orders/data/datasource/orders_remote_data_source.dart';
import 'package:delivery_manager/features/orders/data/models/manager_order_model.dart';
import 'package:delivery_manager/features/orders/data/repository/orders_repository_impl.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/domain/repository/base_orders_repository.dart';
import 'package:delivery_manager/features/orders/domain/usecases/orders_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseOrdersRemoteDataSource {}

class _MockRepository extends Mock implements BaseOrdersRepository {}

/// Every order on the platform, as the server lists them for the manager
/// (`/manager/orders`, 10 at a time, of a status group and some local days)
/// and gives one whole with its timeline (`/manager/orders/{id}`).
void main() {
  setUpAll(() => registerFallbackValue(const OrdersQuery()));

  group('an order on the list', () {
    test('reads who placed, prepared, carried and let it through', () {
      final order = ManagerOrderModel.fromJson(managerOrderJson());

      expect(order.id, 41);
      expect(order.number, 'K7R3X');
      expect(order.status, 'delivered');
      expect(order.type, 'delivery');
      expect(order.paymentMethod, 'cash');
      expect(order.paymentStatus, 'paid');
      expect(order.customerName, 'Samir Haddad');
      expect(order.customerPhone, '+213555111222');
      expect(order.restaurant?.name, 'Chez Lyes');
      expect(order.restaurant?.address, '12 rue Didouche Mourad, Alger');
      expect(order.driver?.name, 'Karim');
      expect(order.previousDriver, isNull);
      expect(order.operator, const OrderOperator(name: 'Nadia', refused: false));
      expect(order.reason, isNull);
    });

    test('knows a shop\'s order from a restaurant\'s, which an older server '
        'does not tell', () {
      bool isStore(Map<String, dynamic> json) =>
          ManagerOrderModel.fromJson(json).isStore;
      final older = managerOrderJson();
      (older['restaurant'] as Map<String, dynamic>).remove('store_type');

      expect(isStore(managerOrderJson(storeType: 'store')), isTrue);
      expect(isStore(managerOrderJson()), isFalse);
      expect(isStore(older), isFalse);
      expect(isStore(managerOrderJson(restaurant: null)), isFalse);
      expect(
        ManagerOrderModel.fromJson(managerOrderJson(storeType: 'store')),
        isNot(ManagerOrderModel.fromJson(managerOrderJson())),
      );
    });

    test('its time is the server\'s UTC on the phone\'s clock', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(scheduledFor: '2026-10-01T18:30:00.000000Z'),
      );

      expect(order.placedAt, DateTime.utc(2026, 9, 30, 10, 40).toLocal());
      expect(order.scheduledFor, DateTime.utc(2026, 10, 1, 18, 30).toLocal());
    });

    test('reads its price: the dishes, each coupon with what it was on and '
        'who made it, the gift, the fee', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(
          coupons: [
            {'code': 'WELCOME', 'amount': 150},
            {
              'code': 'FREEDEL',
              'amount': 100,
              'target': 'delivery_fee',
              'issuer': 'restaurant',
            },
          ],
          birthdayGift: 100,
        ),
      );

      expect(
        order.price,
        const OrderPrice(
          dishes: 1600,
          coupons: [
            // Without a target, on the dishes: the server's default
            OrderCoupon(code: 'WELCOME', amount: 150),
            OrderCoupon(
              code: 'FREEDEL',
              amount: 100,
              target: 'delivery_fee',
              issuer: 'restaurant',
            ),
          ],
          birthdayGift: 100,
          deliveryFee: 200,
          total: 1450,
        ),
      );
    });

    test('where the delivery fee came from: the rain, the hour slot', () {
      final price = ManagerOrderModel.fromJson(
        managerOrderJson(deliveryFeeRain: 60, slotPricePerMeter: 0.05),
      ).price;

      expect(price.deliveryFeeRain, 60);
      expect(price.slotPricePerMeter, 0.05);
      // An order placed before 2026-12-17 says neither
      final before = ManagerOrderModel.fromJson(managerOrderJson()).price;
      expect((before.deliveryFeeRain, before.slotPricePerMeter), (0, null));
    });

    test('what the customer added to the fee to find a driver, none from an '
        'older server', () {
      final sent = managerOrderJson(deliveryFeeAdded: 50);
      expect(ManagerOrderModel.fromJson(sent).price.deliveryFeeAdded, 50);

      sent.remove('delivery_fee_added');
      expect(ManagerOrderModel.fromJson(sent).price.deliveryFeeAdded, 0);
    });

    test('an operator\'s refusal, with its reason', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(
          status: 'operator_rejected',
          driver: null,
          operator: {'name': 'Nadia', 'decision': 'rejected'},
          reason: 'Suspicious behavior',
        ),
      );

      expect(order.operator, const OrderOperator(name: 'Nadia', refused: true));
      expect(order.reason, 'Suspicious behavior');
    });

    test('a trusted customer\'s order names no operator', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(operator: null),
      );

      expect(order.operator, isNull);
    });

    test('an operator nobody knows any more has no name', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(operator: {'name': null, 'decision': 'confirmed'}),
      );

      expect(order.operator, const OrderOperator(refused: false));
    });

    test('a driver who gave it back, while no other has it', () {
      final order = ManagerOrderModel.fromJson(
        managerOrderJson(
          status: 'ready_for_pickup',
          driver: null,
          previousDriver: {'id': 12, 'name': 'Karim', 'phone': null},
        ),
      );

      expect(order.driver, isNull);
      expect(order.previousDriver, const OrderContact(name: 'Karim'));
    });
  });

  group('an order, whole', () {
    test('reads the customer, the dishes and the platform\'s shares', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson()['data'] as Map<String, dynamic>,
      );

      expect(details.order.number, 'K7R3X');
      expect(details.customerEmail, 'samir@example.com');
      expect(details.address, '5 rue Larbi Ben M\'hidi, Alger');
      expect(details.instructions, 'Second floor');
      expect(details.dishes.map((dish) => dish.name), [
        'Pizza Margherita',
        'Lemonade',
      ]);
      expect(details.dishes.first.quantity, 2);
      expect(details.dishes.first.total, 1200);
      expect(details.dishes.first.instructions, 'Well done');
      expect(details.dishes.first.options, const [
        DishOption(name: 'Olives', state: 'no'),
        DishOption(name: 'Cheese', state: 'extra'),
        DishOption(name: 'Onions', state: 'no', defaultState: 'no'),
      ]);
      expect(
        details.commission,
        const OrderCommission(
          dishesPercentage: 10,
          dishesAmount: 160,
          deliveryPercentage: 20,
          deliveryAmount: 40,
        ),
        reason: 'MySQL\'s decimals come as strings',
      );
    });

    test('what a shop did not have, apart from the dishes, and the total '
        'before', () {
      OrderDetails read(Map<String, dynamic> json) =>
          OrderDetailsModel.fromJson(json['data'] as Map<String, dynamic>);

      final details = read(
        orderDetailsJson(
          missingItems: [
            {'name': 'Yaourt nature', 'quantity': 2},
          ],
          originalTotalAmount: 1850,
        ),
      );
      expect(details.dishes, hasLength(2));
      expect(details.missingItems, const [
        MissingItem(name: 'Yaourt nature', quantity: 2),
      ]);
      expect((details.originalTotalAmount, details.order.price.total), (
        1850,
        1800,
      ));

      // A whole order, and an older server's answer
      final older = orderDetailsJson();
      (older['data'] as Map)
        ..remove('missing_items')
        ..remove('original_total_amount');
      for (final whole in [read(orderDetailsJson()), read(older)]) {
        expect(whole.missingItems, isEmpty);
        expect(whole.originalTotalAmount, isNull);
      }
    });

    test('what a shop\'s customer chose for a missing product', () {
      IfItemMissing? read(String? choice) => OrderDetailsModel.fromJson(
        orderDetailsJson(ifItemMissing: choice)['data'] as Map<String, dynamic>,
      ).ifItemMissing;

      expect(read('remove'), IfItemMissing.remove);
      expect(read('cancel'), IfItemMissing.cancel);
      expect(read(null), isNull, reason: 'a restaurant\'s order');
      expect(read('replace'), isNull, reason: 'a choice this app has no word for');
    });

    test('placed since 2026-12-16: a discount\'s centimes, the rounding and '
        'its money, as the server keeps it', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          order: managerOrderJson(
            coupons: [
              {'code': 'SIXTY', 'amount': 233.75, 'target': 'subtotal'},
            ],
            birthdayGift: 12.5,
            // 1800 − 233.75 − 12.5 = 1553.75, rounded up to 1555
            rounding: 1.25,
          ),
          money: orderMoneyJson(),
        )['data'] as Map<String, dynamic>,
      );

      expect(details.order.price.coupons.single.amount, 233.75);
      expect(details.order.price.birthdayGift, 12.5);
      expect(details.order.price.rounding, 1.25);
      expect(details.order.price.total, 1555);
      final money = details.money!;
      expect(money.collector, 'driver');
      expect(money.isShared, isTrue);
      expect(money['restaurant_rate'], 8);
      expect(money['system_result'], -208);
      expect(money['system_owes_restaurant'], 208);
      expect(money['system_owes_restaurant'], isA<int>(), reason: '208.0 reads "208"');
      expect(money.settledAt, DateTime.utc(2026, 12, 16, 11, 28).toLocal());
      expect(money.reversedAt, isNull);
    });

    test('placed earlier: no money, whole amounts, no rounding', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          order: managerOrderJson(
            coupons: [
              {'code': 'WELCOME', 'amount': 150.0},
            ],
          ),
        )['data'] as Map<String, dynamic>,
      );

      expect(details.money, isNull);
      expect(details.order.price.rounding, 0);
      expect(details.order.price.coupons.single.amount, isA<int>());
    });

    test('a delivery no driver took has no share of the cash yet', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          money: orderMoneyJson(
            overrides: {for (final name in driverFiguresOfMoney) name: null},
          ),
        )['data'] as Map<String, dynamic>,
      );

      expect(details.money!.isShared, isFalse);
      expect(details.money!.amounts['driver_keeps'], isNull);
      expect(details.money!['driver_keeps'], 0);
    });

    test('an order not delivered yet has its rates, not its amounts', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          commission: const {
            'order_percentage': '10.00',
            'order_amount': null,
            'delivery_percentage': null,
            'delivery_amount': null,
          },
        )['data'] as Map<String, dynamic>,
      );

      expect(details.commission, const OrderCommission(dishesPercentage: 10));
    });

    test('reads its timeline, oldest first, with who took each step', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson()['data'] as Map<String, dynamic>,
      );

      expect(details.timeline.map((step) => step.type), [
        'placed',
        'operator_confirmed',
        'received_by_restaurant',
        'restaurant_accepted',
        'preparing',
        'ready',
        'driver_assigned',
        'picked_up',
        'driver_arrived',
        'delivered',
      ]);
      expect(
        details.timeline[1],
        OrderStep(
          type: 'operator_confirmed',
          at: DateTime.utc(2026, 9, 30, 10, 42).toLocal(),
          status: 'operator_confirmed',
          byRole: 'operator',
          byName: 'Nadia',
          notes: 'Called the customer',
        ),
      );
      expect(details.timeline[2].byRole, isNull, reason: 'the system');
      expect(details.timeline[6].driver, 'Karim');
    });

    test('the step of an addition says how much', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          timeline: [
            orderStepJson('placed', '2026-09-30T10:40:00.000000Z'),
            orderStepJson(
              'fee_added',
              '2026-09-30T10:52:00.000000Z',
              status: 'restaurant_confirmed',
              role: 'customer',
              name: 'Samir Haddad',
              amount: 50,
            ),
          ],
        )['data'] as Map<String, dynamic>,
      );

      expect(details.timeline.map((step) => step.amount), [null, 50]);
      expect(details.timeline.first, isNot(details.timeline.last));
    });

    test('a step without a time is left out', () {
      final details = OrderDetailsModel.fromJson(
        orderDetailsJson(
          timeline: [
            orderStepJson('placed', '2026-09-30T10:40:00.000000Z'),
            orderStepJson('ready', ''),
          ],
        )['data'] as Map<String, dynamic>,
      );

      expect(details.timeline.map((step) => step.type), ['placed']);
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late OrdersRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = OrdersRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('lists a page of a group\'s orders of some local days', () async {
      backend.reply(
        'GET',
        '/manager/orders',
        body: managerOrdersJson(
          [managerOrderJson(), managerOrderJson(id: 40, number: 'FH7K2')],
          currentPage: 2,
          hasMore: true,
        ),
      );

      final page = await source.getOrders(
        OrdersQuery(
          group: OrderGroup.cancelled,
          from: DateTime(2026, 9, 27),
          to: DateTime(2026, 9, 30),
          page: 2,
        ),
      );

      expect(page.orders.map((order) => order.number), ['K7R3X', 'FH7K2']);
      expect(page.currentPage, 2);
      expect(page.hasMore, isTrue);
      expect(backend.last('GET', '/manager/orders').query, {
        'page': 2,
        'per_page': 10,
        'status_group': 'cancelled',
        'date_from': '2026-09-27',
        'date_to': '2026-09-30',
      });
    });

    test('every order of every day: no group and no days sent', () async {
      backend.reply('GET', '/manager/orders', body: managerOrdersJson([]));

      final page = await source.getOrders(const OrdersQuery());

      expect(page.orders, isEmpty);
      expect(page.hasMore, isFalse);
      expect(backend.last('GET', '/manager/orders').query, {
        'page': 1,
        'per_page': 10,
      });
    });

    test('the orders of a code, or of a campaign, page after page', () async {
      backend.reply('GET', '/manager/orders', body: managerOrdersJson([]));

      await source.getOrders(const OrdersQuery(couponId: 31).nextPage());
      expect(backend.last('GET', '/manager/orders').query, {
        'page': 2,
        'per_page': 10,
        'coupon_id': 31,
      });

      await source.getOrders(
        const OrdersQuery(group: OrderGroup.finished, campaignId: 8),
      );
      expect(backend.last('GET', '/manager/orders').query, {
        'page': 1,
        'per_page': 10,
        'status_group': 'finished',
        'campaign_id': 8,
      });
    });

    test('reads one order, whole', () async {
      backend.reply('GET', '/manager/orders/41', body: orderDetailsJson());

      final details = await source.getOrderDetails(41);

      expect(details.order.id, 41);
      expect(details.timeline, hasLength(10));
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail(
          'GET',
          '/manager/orders',
          DioExceptionType.connectionError,
        );

        await expectLater(
          source.getOrders(const OrdersQuery()),
          throwsA(isA<NetworkException>()),
        );
      });

      test('an order that does not exist says so', () async {
        backend.reply(
          'GET',
          '/manager/orders/99',
          status: 404,
          body: failure('Order not found'),
        );

        await expectLater(
          source.getOrderDetails(99),
          throwsA(
            isA<ServerException>().having(
              (e) => e.message,
              'message',
              'Order not found',
            ),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late OrdersRepositoryImpl repository;
    final details = OrderDetailsModel.fromJson(
      orderDetailsJson()['data'] as Map<String, dynamic>,
    );

    setUp(() {
      source = _MockSource();
      repository = OrdersRepositoryImpl(remoteDataSource: source);
    });

    test('passes an order through', () async {
      when(() => source.getOrderDetails(41)).thenAnswer((_) async => details);

      expect(
        await repository.getOrderDetails(41),
        Right<Failure, OrderDetails>(details),
      );
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.getOrderDetails(99)).thenAnswer(
        (_) async => throw const ServerException(message: 'Order not found'),
      );

      expect(
        await repository.getOrderDetails(99),
        const Left<Failure, OrderDetails>(ServerFailure('Order not found')),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getOrders(any())).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getOrders(const OrdersQuery()),
        const Left<Failure, OrdersPage>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;
    const query = OrdersQuery(group: OrderGroup.finished, page: 2);
    final details = OrderDetailsModel.fromJson(
      orderDetailsJson()['data'] as Map<String, dynamic>,
    );

    setUp(() => repository = _MockRepository());

    test('get a page', () async {
      const page = OrdersPage(orders: [], currentPage: 2, hasMore: false);
      await expectPassThrough<OrdersPage>(
        stub: (answer) => when(
          () => repository.getOrders(query),
        ).thenAnswer((_) async => answer),
        run: () => GetOrdersUseCase(repository)(query),
        value: page,
        verifyForwarded: () => verify(() => repository.getOrders(query)),
      );
    });

    test('get an order', () async {
      await expectPassThrough<OrderDetails>(
        stub: (answer) => when(
          () => repository.getOrderDetails(41),
        ).thenAnswer((_) async => answer),
        run: () => GetOrderDetailsUseCase(repository)(41),
        value: details,
        verifyForwarded: () => verify(() => repository.getOrderDetails(41)),
      );
    });
  });
}
