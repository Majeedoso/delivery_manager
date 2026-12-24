import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/orders/data/models/manager_order_model.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The manager's Orders page (the owner's ask, 2026-12-09): every order of a
/// status group and some local days, chosen as on the restaurant app's
/// lists, opening on today's; 10 at a time as it is scrolled; each on the
/// restaurant's card, with who placed, prepared, carried and let it through.
void main() {
  late MockOrdersBloc orders;
  late StreamController<OrdersState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final sep = [for (var day = 0; day <= 31; day++) DateTime(2026, 9, day)];
  final today = OrdersQuery(from: sep[30], to: sep[30]);

  ManagerOrder order(Map<String, dynamic> json) =>
      ManagerOrderModel.fromJson(json);

  final delivered = order(managerOrderJson());
  final placedAt = orderTime(DateTime.utc(2026, 9, 30, 10, 40).toLocal());

  /// A coupon of every kind, out of the checkout's order: two on the dishes
  /// (150), the loyalty points' (200), one on the delivery (100) and one on
  /// the whole order (135).
  const everyDiscount = <Map<String, dynamic>>[
    {'code': 'GOLD10', 'amount': 135, 'target': 'final_total', 'issuer': 'manager'},
    {'code': 'LOYAL-1A2B3C4D', 'amount': 200, 'target': 'subtotal', 'issuer': 'loyalty'},
    {'code': 'WELCOME', 'amount': 100, 'target': 'subtotal', 'issuer': 'manager'},
    {'code': 'FREEDEL', 'amount': 100, 'target': 'delivery_fee', 'issuer': 'manager'},
    {'code': 'SPRING', 'amount': 50, 'target': 'subtotal', 'issuer': 'restaurant'},
  ];

  OrdersState listOf(List<ManagerOrder> list, {bool hasMore = false}) =>
      OrdersState(
        query: today,
        status: OrdersStatus.loaded,
        orders: list,
        hasMore: hasMore,
      );

  setUpAll(registerFallbacks);

  setUp(() {
    orders = MockOrdersBloc();
    states = StreamController<OrdersState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    OrdersState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
    OrdersScreen screen = const OrdersScreen(),
  }) => withClock(Clock.fixed(testNow), () {
    whenListen(orders, states.stream, initialState: state ?? listOf([delivered]));
    return pumpPage(
      tester,
      screen,
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      onGenerateRoute: stubRoute,
      blocs: [BlocProvider<OrdersBloc>.value(value: orders)],
    );
  });

  /// The events the page added, oldest first (each read once).
  List<OrdersEvent> added() =>
      verify(() => orders.add(captureAny())).captured.cast<OrdersEvent>();

  /// Picks [label] in the status filter (0) or the period's (1).
  Future<void> choose(WidgetTester tester, int dropdown, String label) =>
      withClock(Clock.fixed(testNow), () async {
        await tester.tap(find.byType(DropdownButton2<String>).at(dropdown));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      });

  /// Picks [day] of September in the From or the To picker.
  Future<void> pickDay(WidgetTester tester, String picker, String day) =>
      withClock(Clock.fixed(testNow), () async {
        await tester.tap(find.text(picker));
        await tester.pumpAndSettle();
        await tester.tap(find.text(day));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      });

  group('the filters', () {
    testWidgets('it opens on today\'s orders, of every status', (tester) async {
      await pump(tester);

      expect(added(), [LoadOrdersEvent(today)]);
      expect(find.text(en.orderGroupAll), findsOneWidget);
      expect(find.text(en.today), findsOneWidget);
    });

    testWidgets('a status group asks for its orders, of the days chosen', (
      tester,
    ) async {
      await pump(tester);
      added();

      for (final group in [
        OrderGroup.current,
        OrderGroup.finished,
        OrderGroup.rejected,
        OrderGroup.cancelled,
        OrderGroup.all,
      ]) {
        await choose(tester, 0, orderGroupLabel(en, group));
        expect(
          added(),
          [LoadOrdersEvent(OrdersQuery(group: group, from: sep[30], to: sep[30]))],
          reason: group.name,
        );
      }
    });

    testWidgets('a period that has a name is the calendar one', (
      tester,
    ) async {
      await pump(tester);
      added();

      await choose(tester, 1, en.thisWeek);
      expect(added(), [
        LoadOrdersEvent(OrdersQuery(from: sep[27], to: sep[30])),
      ], reason: 'since Sunday');

      await choose(tester, 1, en.thisMonth);
      expect(added(), [
        LoadOrdersEvent(OrdersQuery(from: sep[1], to: sep[30])),
      ]);

      await choose(tester, 1, en.thisYear);
      expect(added(), [
        LoadOrdersEvent(OrdersQuery(from: DateTime(2026), to: sep[30])),
      ]);

      await choose(tester, 1, en.all);
      expect(added(), [const LoadOrdersEvent(OrdersQuery())], reason: 'any day');
    });

    testWidgets('a status and some days go together', (tester) async {
      await pump(tester);
      await choose(tester, 1, en.thisWeek);
      await choose(tester, 0, en.orderGroupFinished);
      added();

      await choose(tester, 1, en.today);

      expect(added(), [
        LoadOrdersEvent(
          OrdersQuery(group: OrderGroup.finished, from: sep[30], to: sep[30]),
        ),
      ]);
    });

    testWidgets('a date range opens on the last 7 days, and its days are '
        'picked as on the restaurant\'s lists', (tester) async {
      await pump(tester);
      added();

      await choose(tester, 1, en.dateRange);
      expect(added(), [
        LoadOrdersEvent(OrdersQuery(from: sep[24], to: sep[30])),
      ]);

      await pickDay(tester, en.to, '25');
      expect(added(), [
        LoadOrdersEvent(OrdersQuery(from: sep[24], to: sep[25])),
      ]);

      await pickDay(tester, en.from, '28');
      expect(added(), [
        LoadOrdersEvent(
          OrdersQuery(from: sep[28], to: DateTime(2026, 10, 4)),
        ),
      ], reason: 'a From after the To moves the To six days after it');
    });
  });

  group('the orders of a code or a campaign', () {
    testWidgets('a code\'s: named in the title, of every day', (tester) async {
      await pump(
        tester,
        screen: const OrdersScreen(couponId: 31, label: 'FB10'),
      );

      expect(added(), [const LoadOrdersEvent(OrdersQuery(couponId: 31))]);
      expect(find.widgetWithText(AppBar, en.ordersWith('FB10')), findsOneWidget);
      expect(find.text(en.all), findsOneWidget);
    });

    testWidgets('a campaign\'s, whatever status is chosen', (tester) async {
      await pump(
        tester,
        screen: const OrdersScreen(campaignId: 8, label: 'Ramadan'),
      );
      expect(added(), [const LoadOrdersEvent(OrdersQuery(campaignId: 8))]);

      await choose(tester, 0, en.orderGroupFinished);

      expect(added(), [
        const LoadOrdersEvent(
          OrdersQuery(group: OrderGroup.finished, campaignId: 8),
        ),
      ]);
    });
  });

  group('the list', () {
    testWidgets('a tap opens the order', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);

      await tester.tap(find.text(en.orderNumber('K7R3X')));
      await tester.pumpAndSettle();

      expect(routes.last.name, AppRoutes.orderDetails);
      expect(routes.lastArguments, {'id': 41});
    });

    testWidgets('a short page with more behind asks for the next one', (
      tester,
    ) async {
      await pump(tester, state: listOf([delivered], hasMore: true));

      expect(added(), [LoadOrdersEvent(today), const LoadMoreOrdersEvent()]);
    });

    testWidgets('the end of a long list asks for the next page once', (
      tester,
    ) async {
      final ten = [
        for (var id = 50; id > 40; id--)
          order(managerOrderJson(id: id, number: 'FHK$id')),
      ];
      await pump(tester, state: listOf(ten, hasMore: true));
      expect(added(), [LoadOrdersEvent(today)]);

      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();

      expect(added(), [const LoadMoreOrdersEvent()]);
    });

    testWidgets('none for these filters: says so, and a pull reads them '
        'again', (tester) async {
      await pump(tester, state: listOf([]));
      added();

      expect(find.text(en.noOrdersForFilters), findsOneWidget);
      await tester.fling(
        find.text(en.noOrdersForFilters),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(added(), [LoadOrdersEvent(today)]);
    });

    testWidgets('that cannot be read: says why, and tries again', (
      tester,
    ) async {
      await pump(
        tester,
        state: OrdersState(
          query: today,
          status: OrdersStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      added();

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [LoadOrdersEvent(today)]);
    });

    testWidgets('a next page that fails is said once, and the list stays', (
      tester,
    ) async {
      await pump(tester);
      added();

      states.add(
        listOf([delivered]).copyWith(actionFailure: 'Network connection error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(find.text(en.orderNumber('K7R3X')), findsOneWidget);
      expect(added(), [const ClearOrdersFailureEvent()]);
    });
  });

  group('a card', () {
    testWidgets('its number and type, who placed, prepared, carried and let '
        'it through, what it cost, when, and what became of it', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text(en.orderNumber('K7R3X')), findsOneWidget);
      expect(find.text(en.orderTypeDelivery), findsOneWidget);
      expect(
        find.text('Samir Haddad · \u2066+213555111222\u2069'),
        findsOneWidget,
      );
      expect(find.text('Chez Lyes'), findsOneWidget);
      expect(find.text('Karim'), findsOneWidget);
      expect(find.text(en.orderConfirmedByOperator('Nadia')), findsOneWidget);
      expect(find.text(en.orderDishesTotal), findsOneWidget);
      expect(find.text('1600 DZD'), findsOneWidget);
      expect(find.text(en.deliveryFee), findsOneWidget);
      expect(find.text('200 DZD'), findsOneWidget);
      expect(find.text(en.orderNetTotal), findsOneWidget);
      expect(find.text('1800 DZD'), findsOneWidget);
      expect(
        find.textContaining(en.orderDishesDiscount),
        findsNothing,
        reason: 'no coupon: no discount, nor a total after it',
      );
      expect(find.text('${en.paymentCash} · ${en.paymentPaid}'), findsOneWidget);
      expect(find.text(placedAt), findsOneWidget);
      expect(find.text(en.orderStatusDelivered), findsOneWidget);
    });

    testWidgets('a trusted customer\'s order names no operator', (
      tester,
    ) async {
      await pump(tester, state: listOf([order(managerOrderJson(operator: null))]));

      expect(find.textContaining('Nadia'), findsNothing);
    });

    testWidgets('an operator\'s refusal: who, why, and no driver', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([
          order(
            managerOrderJson(
              status: 'operator_rejected',
              paymentStatus: 'pending',
              driver: null,
              operator: {'name': 'Nadia', 'decision': 'rejected'},
              reason: 'Suspicious behavior',
            ),
          ),
        ]),
      );

      expect(find.text(en.orderRefusedByOperator('Nadia')), findsOneWidget);
      expect(
        find.text('${en.rejectionReason}: Suspicious behavior'),
        findsOneWidget,
      );
      expect(find.text(en.orderStatusRefusedByOperator), findsOneWidget);
      expect(find.text(en.orderNoDriverYet), findsOneWidget);
      expect(
        find.text('${en.paymentCash} · ${en.paymentNotPaidYet}'),
        findsOneWidget,
      );
    });

    testWidgets('the driver who gave it back, while no other has it', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([
          order(
            managerOrderJson(
              status: 'ready_for_pickup',
              driver: null,
              previousDriver: {'id': 12, 'name': 'Karim', 'phone': null},
            ),
          ),
        ]),
      );

      expect(find.text(en.orderPreviousDriver('Karim')), findsOneWidget);
    });

    testWidgets('a takeout has no driver and no delivery fee, and is handed '
        'over', (tester) async {
      await pump(
        tester,
        state: listOf([
          order(managerOrderJson(type: 'takeout', driver: null)),
        ]),
      );

      expect(find.text(en.orderTypeTakeout), findsOneWidget);
      expect(find.text(en.orderNoDriverYet), findsNothing);
      expect(find.text(en.orderStatusHandedToCustomer), findsOneWidget);
      expect(find.text(en.deliveryFee), findsNothing);
      expect(
        find.text('1600 DZD'),
        findsNWidgets(2),
        reason: 'the dishes are the net total',
      );
    });

    testWidgets('a shop\'s order speaks of the store and its products', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([
          order(
            managerOrderJson(
              status: 'restaurant_confirmed',
              type: 'takeout',
              storeType: 'store',
              restaurant: {'id': 9, 'name': 'Superette Nour'},
              driver: null,
              coupons: [
                {'code': 'WELCOME', 'amount': 150, 'target': 'subtotal'},
                {'code': 'GOLD10', 'amount': 50, 'target': 'final_total'},
              ],
            ),
          ),
        ]),
      );

      expect(find.text('Superette Nour'), findsOneWidget);
      expect(find.text(en.storePickup), findsOneWidget);
      expect(find.text(en.orderProductsTotal), findsOneWidget);
      expect(find.text(en.orderProductsDiscount), findsOneWidget);
      expect(find.text(en.orderTotalAfterProductsDiscount), findsOneWidget);
      expect(find.text(en.orderStatusAcceptedByStore), findsOneWidget);
      expect(find.byIcon(Icons.storefront), findsOneWidget);
      expect(find.textContaining(aboutARestaurant), findsNothing);
    });

    testWidgets('a scheduled order says for when; each discount is said with '
        'its codes and the total it leaves, in the checkout\'s order', (
      tester,
    ) async {
      await pump(
        tester,
        state: listOf([
          order(
            managerOrderJson(
              scheduledFor: '2026-10-01T18:30:00.000000Z',
              coupons: everyDiscount,
              birthdayGift: 115,
            ),
          ),
        ]),
      );

      expect(
        find.text(
          en.orderScheduledFor(
            orderTime(DateTime.utc(2026, 10, 1, 18, 30).toLocal()),
          ),
        ),
        findsOneWidget,
      );
      var above = double.negativeInfinity;
      for (final (label, amount) in [
        (en.orderDishesTotal, '1600 DZD'),
        (en.orderDishesDiscount, '−150 DZD'),
        ('WELCOME, SPRING', null),
        (en.orderTotalAfterDishesDiscount, '1450 DZD'),
        (en.orderLoyaltyDiscount, '−200 DZD'),
        ('LOYAL-1A2B3C4D', null),
        (en.orderTotalAfterLoyaltyDiscount, '1250 DZD'),
        (en.deliveryFee, '200 DZD'),
        (en.orderDeliveryDiscount, '−100 DZD'),
        ('FREEDEL', null),
        (en.orderTotalAfterDeliveryDiscount, '1350 DZD'),
        (en.orderWholeOrderDiscount, '−135 DZD'),
        ('GOLD10', null),
        (en.orderTotalAfterWholeOrderDiscount, '1215 DZD'),
        (en.orderBirthdayGift, '−115 DZD'),
        (en.orderNetTotal, '1100 DZD'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        if (amount != null) {
          expect(find.text(amount), findsOneWidget, reason: amount);
        }
        final top = tester.getTopLeft(find.text(label)).dy;
        expect(top, greaterThan(above), reason: '$label, under the line above');
        above = top;
      }
    });

    test('every status the server knows is said', () {
      for (final status in backendOrderStatuses) {
        expect(orderStatusLabel(en, status), isNot(status), reason: status);
      }
    });

    test('no status of a shop\'s order speaks of a restaurant', () {
      expect(
        orderStatusLabel(en, 'operator_confirmed', isStore: true),
        en.orderStatusWaitingForStore,
      );
      expect(
        orderStatusLabel(en, 'restaurant_rejected', isStore: true),
        en.orderStatusRefusedByStore,
      );
      for (final language in ['en', 'fr', 'ar']) {
        final l10n = lookupAppLocalizations(Locale(language));
        for (final status in backendOrderStatuses) {
          expect(
            orderStatusLabel(l10n, status, type: 'takeout', isStore: true),
            allOf(isNot(status), isNot(contains(aboutARestaurant))),
            reason: '$language: $status',
          );
        }
      }
    });
  });

  group('the price, step by step', () {
    List<(String, String, bool, String?)> stepsOf(Map<String, dynamic> json) =>
        orderPriceSteps(en, order(json));

    test('no discount: the dishes, the delivery fee and the net total', () {
      expect(stepsOf(managerOrderJson()), [
        (en.orderDishesTotal, '1600 DZD', false, null),
        (en.deliveryFee, '200 DZD', false, null),
        (en.orderNetTotal, '1800 DZD', true, null),
      ]);
    });

    test('every discount, in the order the checkout takes them off, with its '
        'codes and the total it leaves', () {
      expect(
        stepsOf(managerOrderJson(coupons: everyDiscount, birthdayGift: 115)),
        [
          (en.orderDishesTotal, '1600 DZD', false, null),
          (en.orderDishesDiscount, '−150 DZD', false, 'WELCOME, SPRING'),
          (en.orderTotalAfterDishesDiscount, '1450 DZD', true, null),
          (en.orderLoyaltyDiscount, '−200 DZD', false, 'LOYAL-1A2B3C4D'),
          (en.orderTotalAfterLoyaltyDiscount, '1250 DZD', true, null),
          (en.deliveryFee, '200 DZD', false, null),
          (en.orderDeliveryDiscount, '−100 DZD', false, 'FREEDEL'),
          (en.orderTotalAfterDeliveryDiscount, '1350 DZD', true, null),
          (en.orderWholeOrderDiscount, '−135 DZD', false, 'GOLD10'),
          (en.orderTotalAfterWholeOrderDiscount, '1215 DZD', true, null),
          (en.orderBirthdayGift, '−115 DZD', false, null),
          (en.orderNetTotal, '1100 DZD', true, null),
        ],
      );
    });

    test('under the delivery fee, where it came from: the hour slot\'s price '
        'and the rain, each only when there is one', () {
      Map<String, dynamic> feeFrom({num? slotPrice, int rain = 0}) =>
          managerOrderJson(deliveryFeeRain: rain, slotPricePerMeter: slotPrice);

      final hour = en.orderFeeHourPrice(
        en.feeSessionPriceText('0.05', en.currency),
      );
      final rain = en.orderFeeRain(en.rainExtra('60', en.currency));
      expect(stepsOf(feeFrom(slotPrice: 0.05, rain: 60))[1], (
        en.deliveryFee,
        '200 DZD',
        false,
        '$hour · $rain',
      ));
      expect(stepsOf(feeFrom(rain: 60))[1].$4, rain);
      expect(
        stepsOf(feeFrom(slotPrice: 2))[1].$4,
        en.orderFeeHourPrice(en.feeSessionPriceText('2', en.currency)),
      );
      expect(stepsOf(feeFrom())[1].$4, isNull);
    });

    test('the total the last discount leaves is the net total, said once', () {
      expect(
        stepsOf(
          managerOrderJson(
            type: 'takeout',
            coupons: [
              {'code': 'WELCOME', 'amount': 150, 'target': 'subtotal'},
            ],
          ),
        ),
        [
          (en.orderDishesTotal, '1600 DZD', false, null),
          (en.orderDishesDiscount, '−150 DZD', false, 'WELCOME'),
          (en.orderNetTotal, '1450 DZD', true, null),
        ],
      );
      expect(
        stepsOf(
          managerOrderJson(
            coupons: [
              {'code': 'GOLD10', 'amount': 180, 'target': 'final_total'},
            ],
          ),
        ),
        [
          (en.orderDishesTotal, '1600 DZD', false, null),
          (en.deliveryFee, '200 DZD', false, null),
          (en.orderWholeOrderDiscount, '−180 DZD', false, 'GOLD10'),
          (en.orderNetTotal, '1620 DZD', true, null),
        ],
      );
    });
  });

  final everyStatus = [
    for (final (index, status) in backendOrderStatuses.indexed)
      order(
        managerOrderJson(
          id: index + 1,
          status: status,
          customerName: 'Abdelkader Benmohamed-Boumediene',
          restaurant: {'id': 3, 'name': 'Pizzeria Le Phare du Port d\'Alger'},
          operator: {'name': 'Nadia Belkacem', 'decision': 'rejected'},
          reason: 'The restaurant was closed for the holiday',
          scheduledFor: '2026-10-01T18:30:00.000000Z',
          coupons: everyDiscount,
          birthdayGift: 115,
        ),
      ),
  ];

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('every status fits a phone in ${locale.languageCode}', (
      tester,
    ) async {
      await pump(tester, state: listOf(everyStatus), locale: locale);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.tap(find.byType(DropdownButton2<String>).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, state: listOf(everyStatus), themeMode: ThemeMode.dark);
    expectReadable(tester);
  });
}
