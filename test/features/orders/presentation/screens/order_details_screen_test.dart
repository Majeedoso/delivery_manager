import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/orders/data/models/manager_order_model.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/order_details_screen.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// One order, whole, on the manager's page (the owner's ask, 2026-12-09):
/// its timeline from the checkout on (who did what, when, and why for a
/// refusal, a cancellation or a driver giving it back), who placed,
/// prepared and carried it, its dishes, its price with the platform's
/// shares, and how it was paid.
void main() {
  late MockOrdersBloc orders;
  late StreamController<OrdersState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  OrderDetails detailsOf({
    Map<String, dynamic>? order,
    List<Map<String, dynamic>>? timeline,
    Map<String, dynamic>? commission,
    Map<String, dynamic>? money,
    List<Map<String, dynamic>> missingItems = const [],
    int? originalTotalAmount,
    String? ifItemMissing,
  }) => OrderDetailsModel.fromJson(
    orderDetailsJson(
      order: order,
      timeline: timeline,
      money: money,
      missingItems: missingItems,
      originalTotalAmount: originalTotalAmount,
      ifItemMissing: ifItemMissing,
      commission:
          commission ??
          const {
            'order_percentage': '10.00',
            'order_amount': '160.00',
            'delivery_percentage': '20.00',
            'delivery_amount': '40.00',
          },
    )['data'] as Map<String, dynamic>,
  );

  OrdersState shown(OrderDetails details) =>
      OrdersState(detailsStatus: OrdersStatus.loaded, details: details);

  /// The steps of the page's timeline, as the manager reads them.
  String at(String serverTime) => orderTime(DateTime.parse(serverTime).toLocal());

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
    bool settle = true,
  }) {
    whenListen(
      orders,
      states.stream,
      initialState: state ?? shown(detailsOf()),
    );
    return pumpPage(
      tester,
      const OrderDetailsScreen(orderId: 41),
      locale: locale,
      themeMode: themeMode,
      settle: settle,
      blocs: [BlocProvider<OrdersBloc>.value(value: orders)],
    );
  }

  /// The line [label] of the page says [amount].
  Future<void> expectLine(
    WidgetTester tester,
    String label,
    String amount,
  ) async {
    await scrollTo(tester, find.text(label));
    expect(
      find.descendant(
        of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
        matching: find.text(amount),
      ),
      findsOneWidget,
      reason: label,
    );
  }

  List<OrdersEvent> added() =>
      verify(() => orders.add(captureAny())).captured.cast<OrdersEvent>();

  /// The step [label] is on the page, with each line under it.
  Future<void> expectStep(
    WidgetTester tester,
    String label, {
    List<String> lines = const [],
  }) async {
    await scrollTo(tester, find.text(label).last);
    for (final line in lines) {
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(label).last,
            matching: find.byType(Column),
          ).first,
          matching: find.text(line),
        ),
        findsOneWidget,
        reason: '$label: $line',
      );
    }
  }

  group('the timeline', () {
    testWidgets('an order an operator let through, step by step: when, and '
        'who', (tester) async {
      await pump(tester);

      await expectStep(
        tester,
        en.stepPlaced,
        lines: [
          at('2026-09-30T10:40:00Z'),
          '${en.customer}: Samir Haddad',
        ],
      );
      await expectStep(
        tester,
        en.stepOperatorConfirmed,
        lines: [
          at('2026-09-30T10:42:00Z'),
          '${en.operator}: Nadia',
          '${en.notes}: Called the customer',
        ],
      );
      await expectStep(tester, en.stepReceivedByRestaurant);
      await expectStep(
        tester,
        en.orderStatusAcceptedByRestaurant,
        lines: [at('2026-09-30T10:44:00Z'), '${en.restaurant}: Chez Lyes'],
      );
      await expectStep(tester, en.stepPreparing);
      await expectStep(tester, en.orderStatusReady);
      await expectStep(
        tester,
        en.stepDriverAssigned('Karim'),
        lines: [at('2026-09-30T11:02:00Z')],
      );
      await expectStep(
        tester,
        en.orderStatusPickedUp,
        lines: ['${en.driver}: Karim'],
      );
      await expectStep(tester, en.orderStatusDriverAtDoor);
      await expectStep(
        tester,
        en.orderStatusDelivered,
        lines: [at('2026-09-30T11:28:00Z'), '${en.driver}: Karim'],
      );
    });

    testWidgets('a trusted customer\'s order went through without an '
        'operator', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(operator: null, status: 'operator_confirmed'),
            timeline: [
              orderStepJson(
                'placed',
                '2026-09-30T10:40:00Z',
                status: 'operator_confirmed',
                role: 'customer',
                name: 'Samir Haddad',
              ),
              orderStepJson('auto_confirmed', '2026-09-30T10:40:00Z'),
              orderStepJson('received_by_restaurant', '2026-09-30T10:40:00Z'),
            ],
          ),
        ),
      );

      expect(find.text(en.stepAutoConfirmed), findsOneWidget);
      expect(find.text(en.stepReceivedByRestaurant), findsOneWidget);
      expect(find.textContaining(en.operator), findsNothing);
    });

    testWidgets('an order given back keeps both drivers, why, and the '
        'operator\'s resend', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            timeline: [
              orderStepJson(
                'driver_assigned',
                '2026-09-30T11:02:00Z',
                status: 'driver_assigned',
                driver: 'Karim',
              ),
              orderStepJson(
                'driver_gave_back',
                '2026-09-30T11:05:00Z',
                status: 'driver_assigned',
                role: 'driver',
                name: 'Karim',
                reason: 'Vehicle problem',
                notes: 'Flat tyre',
              ),
              orderStepJson(
                'resent_to_pool',
                '2026-09-30T11:07:00Z',
                status: 'ready_for_pickup',
                role: 'operator',
                name: 'Nadia',
              ),
              orderStepJson(
                'driver_declined',
                '2026-09-30T11:08:00Z',
                role: 'driver',
                name: 'Amine',
                reason: 'Too far',
              ),
              orderStepJson(
                'driver_assigned',
                '2026-09-30T11:09:00Z',
                status: 'driver_assigned',
                driver: 'Yacine',
              ),
            ],
          ),
        ),
      );

      await expectStep(tester, en.stepDriverAssigned('Karim'));
      await expectStep(
        tester,
        en.stepDriverGaveBack,
        lines: [
          '${en.driver}: Karim',
          '${en.rejectionReason}: Vehicle problem',
          '${en.notes}: Flat tyre',
        ],
      );
      await expectStep(
        tester,
        en.stepResentToPool,
        lines: ['${en.operator}: Nadia'],
      );
      await expectStep(
        tester,
        en.stepDriverDeclined,
        lines: ['${en.driver}: Amine', '${en.rejectionReason}: Too far'],
      );
      await expectStep(tester, en.stepDriverAssigned('Yacine'));
    });

    testWidgets('a held order prepared again, and the alert of no driver', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            timeline: [
              orderStepJson(
                'no_driver_alert',
                '2026-09-30T11:10:00Z',
                status: 'ready_for_pickup',
              ),
              orderStepJson(
                'prepare_again',
                '2026-09-30T11:30:00Z',
                status: 'restaurant_confirmed',
                role: 'operator',
                name: 'Nadia',
              ),
            ],
          ),
        ),
      );

      expect(find.text(en.stepNoDriverAlert), findsOneWidget);
      await expectStep(
        tester,
        en.stepPrepareAgain,
        lines: ['${en.operator}: Nadia'],
      );
    });

    // The owner's decision, 2026-12-25: the preferred drivers first, then
    // all of them, then the customer may add to the delivery fee
    testWidgets('the search for a driver: offered to all, then what the '
        'customer added', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            timeline: [
              orderStepJson(
                'opened_to_all',
                '2026-09-30T10:50:00Z',
                status: 'restaurant_confirmed',
              ),
              orderStepJson(
                'fee_added',
                '2026-09-30T10:56:00Z',
                status: 'restaurant_confirmed',
                role: 'customer',
                name: 'Samir Haddad',
                amount: 50,
              ),
            ],
          ),
        ),
      );

      await expectStep(
        tester,
        'Offered to all the drivers',
        lines: [at('2026-09-30T10:50:00Z')],
      );
      await expectStep(
        tester,
        '50 DZD added to the delivery fee',
        lines: [at('2026-09-30T10:56:00Z'), '${en.customer}: Samir Haddad'],
      );
      expect(find.textContaining('Status changed'), findsNothing);
    });

    testWidgets('a cancellation says who cancelled it, and why', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(
              status: 'cancelled_by_operator',
              paymentStatus: 'pending',
              reason: 'Customer unreachable',
            ),
            timeline: [
              orderStepJson(
                'cancelled',
                '2026-09-30T11:40:00Z',
                status: 'cancelled_by_operator',
                role: 'operator',
                name: 'Amine',
                reason: 'Customer unreachable',
              ),
            ],
          ),
        ),
      );

      await expectStep(
        tester,
        en.orderStatusCancelledByOperator,
        lines: [
          '${en.operator}: Amine',
          '${en.rejectionReason}: Customer unreachable',
        ],
      );
    });

    testWidgets('a restaurant\'s refusal and its cancellation are told '
        'apart', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            timeline: [
              orderStepJson(
                'restaurant_rejected',
                '2026-09-30T10:45:00Z',
                role: 'restaurant',
                name: 'Chez Lyes',
              ),
              orderStepJson(
                'restaurant_cancelled',
                '2026-09-30T10:50:00Z',
                role: 'restaurant',
                name: 'Chez Lyes',
              ),
            ],
          ),
        ),
      );

      expect(find.text(en.orderStatusRefusedByRestaurant), findsOneWidget);
      expect(find.text(en.orderStatusCancelledByRestaurant), findsOneWidget);
    });

    testWidgets('a shop\'s steps speak of the store', (tester) async {
      const byShop = ('restaurant', 'Superette Nour');
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(storeType: 'store'),
            timeline: [
              for (final (type, status, by) in [
                ('received_by_restaurant', null, null),
                ('restaurant_accepted', 'restaurant_confirmed', byShop),
                ('restaurant_rejected', 'restaurant_rejected', byShop),
                ('restaurant_cancelled', 'restaurant_rejected', byShop),
                ('prepare_again', 'restaurant_confirmed', ('operator', 'Nadia')),
                ('status_changed', 'operator_confirmed', ('manager', 'Lina')),
              ])
                orderStepJson(
                  type,
                  '2026-09-30T10:45:00Z',
                  status: status,
                  role: by?.$1,
                  name: by?.$2,
                ),
            ],
          ),
        ),
      );

      final shop = '${en.store}: Superette Nour';
      await expectStep(tester, en.stepReceivedByStore);
      await expectStep(tester, en.orderStatusAcceptedByStore, lines: [shop]);
      await expectStep(tester, en.orderStatusRefusedByStore, lines: [shop]);
      await expectStep(tester, en.orderStatusCancelledByStore, lines: [shop]);
      await expectStep(tester, en.stepStorePrepareAgain);
      await expectStep(
        tester,
        en.stepStatusChanged(en.orderStatusWaitingForStore),
      );
    });

    testWidgets('a manager\'s change of status says so', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            timeline: [
              orderStepJson(
                'status_changed',
                '2026-09-30T11:00:00Z',
                status: 'preparing',
                role: 'manager',
                name: 'Lina',
              ),
            ],
          ),
        ),
      );

      await expectStep(
        tester,
        en.stepStatusChanged(en.orderStatusPreparing),
        lines: ['${en.manager}: Lina'],
      );
    });
  });

  group('the order', () {
    testWidgets('who placed, prepared and carried it', (tester) async {
      await pump(tester);

      expect(find.text(en.orderNumber('K7R3X')), findsOneWidget);
      await scrollTo(tester, find.text('samir@example.com'));
      expect(find.text('Samir Haddad'), findsOneWidget);
      expect(find.text('\u2066+213555111222\u2069'), findsOneWidget);
      expect(find.text('5 rue Larbi Ben M\'hidi, Alger'), findsOneWidget);
      expect(
        find.text('${en.orderInstructions}: Second floor'),
        findsOneWidget,
      );
      await scrollTo(tester, find.text('12 rue Didouche Mourad, Alger'));
      expect(find.text('\u2066+213555000111\u2069'), findsOneWidget);
      await scrollTo(tester, find.text('\u2066+213555999888\u2069'));
    });

    testWidgets('its dishes, with the options changed', (tester) async {
      await pump(tester);

      await scrollTo(tester, find.text('2 × Pizza Margherita'));
      expect(find.text('1200 DZD'), findsOneWidget);
      expect(
        find.text('No Olives, Extra Cheese'),
        findsOneWidget,
        reason: 'onions are left out, as they come',
      );
      expect(find.text('Well done'), findsOneWidget);
      await scrollTo(tester, find.text('1 × Lemonade'));
    });

    testWidgets('what a shop did not have, under its products, and the total '
        'before', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            missingItems: [
              {'name': 'Yaourt nature', 'quantity': 2},
            ],
            originalTotalAmount: 1850,
          ),
        ),
      );

      await expectLine(tester, '2 × Pizza Margherita', '1200 DZD');
      await expectLine(tester, '2 × Yaourt nature', en.itemNotAvailable);
      await expectLine(tester, en.orderNetTotal, '1800 DZD');
      await expectLine(tester, en.totalWhenOrdered, '1850 DZD');
    });

    // The owner's ask, 2026-12-24: the operator read it, the manager did not
    for (final (choice, said, red) in [
      ('remove', en.ifMissingRemoveIt, false),
      ('cancel', en.ifMissingCancelOrder, true),
    ]) {
      testWidgets('what a shop\'s customer chose for a missing product: '
          '$choice', (tester) async {
        await pump(
          tester,
          state: shown(
            detailsOf(
              order: managerOrderJson(storeType: 'store'),
              ifItemMissing: choice,
            ),
          ),
        );
        await scrollTo(tester, find.text(said));

        final error = Theme.of(
          tester.element(find.text(said)),
        ).colorScheme.error;
        expect(
          tester.widget<Text>(find.text(said)).style?.color == error,
          red,
          reason: 'red when it cancels the order',
        );
      });
    }

    testWidgets('a restaurant\'s order says no such choice', (tester) async {
      await pump(tester);
      await scrollTo(tester, find.text('1 × Lemonade'));

      expect(find.text(en.ifMissingRemoveIt), findsNothing);
      expect(find.text(en.ifMissingCancelOrder), findsNothing);
    });

    testWidgets('a shop that had nothing: what was missing shows with no '
        'product left', (tester) async {
      final sent = orderDetailsJson(
        order: managerOrderJson(status: 'restaurant_rejected'),
        missingItems: [
          {'name': 'Yaourt nature', 'quantity': 5},
        ],
      )['data'] as Map<String, dynamic>;
      await pump(
        tester,
        state: shown(OrderDetailsModel.fromJson({...sent, 'items': []})),
      );

      await expectLine(tester, '5 × Yaourt nature', en.itemNotAvailable);
      expect(find.text(en.totalWhenOrdered), findsNothing);
    });

    testWidgets('a shop\'s order names the store and its products', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(
              storeType: 'store',
              restaurant: {'id': 9, 'name': 'Superette Nour'},
            ),
          ),
        ),
      );

      await scrollTo(tester, find.text('Superette Nour'));
      expect(find.text(en.store), findsOneWidget);
      expect(find.text(en.restaurant), findsNothing);
      await scrollTo(tester, find.text('2 × Pizza Margherita'));
      expect(find.text(en.orderProducts), findsOneWidget);
      expect(find.text(en.orderDishes), findsNothing);
      await expectLine(tester, en.orderProductsTotal, '1600 DZD');
    });

    testWidgets('a whole order says neither', (tester) async {
      await pump(tester);

      await scrollTo(tester, find.text(en.orderNetTotal));
      expect(find.text(en.itemNotAvailable), findsNothing);
      expect(find.text(en.totalWhenOrdered), findsNothing);
    });

    testWidgets('its price step by step, the platform\'s shares and its '
        'payment', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(
              coupons: [
                {'code': 'WELCOME', 'amount': 150},
              ],
              birthdayGift: 100,
            ),
          ),
        ),
      );

      await scrollTo(tester, find.text('${en.paymentCash} · ${en.paymentPaid}'));
      expect(find.text(en.orderDishesDiscount), findsOneWidget);
      expect(find.text('WELCOME'), findsOneWidget);
      expect(find.text('−150 DZD'), findsOneWidget);
      expect(find.text(en.orderTotalAfterDishesDiscount), findsOneWidget);
      expect(find.text('1450 DZD'), findsOneWidget);
      expect(find.text(en.orderBirthdayGift), findsOneWidget);
      expect(find.text('−100 DZD'), findsOneWidget);
      expect(find.text(en.orderNetTotal), findsOneWidget);
      expect(find.text('1550 DZD'), findsOneWidget);
      expect(find.text(en.platformShareOfDishes('10')), findsOneWidget);
      expect(find.text('160 DZD'), findsOneWidget);
      expect(find.text(en.platformShareOfDelivery('20')), findsOneWidget);
      expect(find.text('40 DZD'), findsOneWidget);
    });

    testWidgets('what the customer added to find a driver, under the fee', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(deliveryFeeRain: 35, deliveryFeeAdded: 50),
          ),
        ),
      );

      await scrollTo(tester, find.text(en.deliveryFee));
      expect(
        find.text('Rain: +35 DZD · Added by the customer: 50 DZD'),
        findsOneWidget,
      );

      states.add(shown(detailsOf()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Added by the customer'), findsNothing);
    });

    testWidgets('a discount\'s centimes and what rounding the payment up to '
        '5 DZD added', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(
              coupons: [
                {'code': 'SIXTY', 'amount': 233.75, 'target': 'subtotal'},
              ],
              rounding: 3.75,
            ),
          ),
        ),
      );

      await expectLine(tester, en.orderDishesDiscount, '−233.75 DZD');
      await expectLine(tester, en.orderTotalAfterDishesDiscount, '1366.25 DZD');
      await expectLine(tester, en.roundedUpTo5, '+3.75 DZD');
      await expectLine(tester, en.orderNetTotal, '1570 DZD');
    });

    testWidgets('placed since 2026-12-16: its settlement, as the platform '
        'reads it (the spec\'s example 9.1)', (tester) async {
      await pump(tester, state: shown(detailsOf(money: orderMoneyJson())));

      for (final (label, amount) in [
        (en.moneyRestaurantCommission('8'), '+28 DZD'),
        (en.moneyDriverCommission('20'), '+14 DZD'),
        (en.moneyCommissionCollected, '0 DZD'),
        (en.moneyCommissionAbsorbed, '42 DZD'),
        (en.moneyPlatformCoupons, '−252 DZD'),
        (en.moneyRoundingIncome, '+2 DZD'),
        (en.moneyOrderResult, '−208 DZD'),
        (en.moneyCollected, '170 DZD'),
        (en.moneyDriverKeeps, '56 DZD'),
        (en.moneyDriverToRestaurant, '114 DZD'),
        (en.moneyHeldForPlatform, '0 DZD'),
        (en.moneyPayableToRestaurantBefore, '210 DZD'),
        (en.moneyRoundingApplied, '−2 DZD'),
        (en.moneyPayableToRestaurant, '208 DZD'),
        (en.moneyPayableToDriver, '0 DZD'),
        (en.moneyOwedByDriver, '0 DZD'),
      ]) {
        await expectLine(tester, label, amount);
      }
      expect(
        find.text(en.moneySettledAt(at('2026-12-16T11:28:00+00:00'))),
        findsOneWidget,
      );
      expect(
        find.text(en.platformShareOfDishes('10')),
        findsNothing,
        reason: 'the settlement says the commissions',
      );
      expect(find.text(en.moneyPayableToDriverBefore), findsNothing);
      expect(find.text(en.moneyOwedByRestaurant), findsNothing);
    });

    // OrderSettlementCalculator's own figures: 1,200 of dishes at 10 %, an
    // operator's bonus of 40 for the driver (the owner's ask, 2026-12-16)
    Map<String, dynamic> bonusMoney(Map<String, dynamic> figures) =>
        orderMoneyJson(
          overrides: {
            'food_subtotal': 1200,
            'restaurant_rate': 10,
            'restaurant_commission_base': 1200,
            'restaurant_commission': 120,
            'restaurant_net': 1080,
            'restaurant_target': 1080,
            'driver_bonus': 40,
            ...figures,
          },
        );

    testWidgets('a bonus an operator gave the driver: the platform pays it '
        'out of its commission, the restaurant gets all its share', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            money: bonusMoney({
              'delivery_fee': 50,
              'order_total': 1250,
              'system_funded_discount': 0,
              'coupon_discount': 0,
              'amount_before_rounding': 1250,
              'customer_payment': 1250,
              'customer_rounding': 0,
              'driver_commission_base': 50,
              'driver_commission': 10,
              'driver_net': 40,
              'system_commission': 130,
              'driver_target': 80,
              'driver_allocation': 80,
              'restaurant_allocation': 1080,
              'commission_collected': 90,
              'rounding_to_restaurant': 0,
              'driver_keeps': 80,
              'driver_to_restaurant': 1080,
              'driver_holds_for_system': 90,
              'driver_owes_system': 90,
              'system_owes_restaurant': 0,
              'system_result': 90,
            }),
          ),
        ),
      );

      for (final (label, amount) in [
        (en.moneyCommissionCollected, '90 DZD'),
        (en.moneyCommissionAbsorbedByBonus, '40 DZD'),
        (en.moneyDriverBonus, '−40 DZD'),
        (en.moneyOrderResult, '+90 DZD'),
        (en.moneyCollected, '1250 DZD'),
        (en.moneyDriverKeeps, '80 DZD'),
        (en.moneyDriverToRestaurant, '1080 DZD'),
        (en.moneyHeldForPlatform, '90 DZD'),
        (en.moneyPayableToRestaurant, '0 DZD'),
        (en.moneyOwedByDriver, '90 DZD'),
      ]) {
        await expectLine(tester, label, amount);
      }
      for (final absent in [
        en.moneyCommissionAbsorbed,
        en.moneyCommissionAbsorbedByCouponsAndBonus,
        en.moneyPlatformCoupons,
      ]) {
        expect(find.text(absent), findsNothing, reason: absent);
      }
    });

    testWidgets('a bonus on an order a platform coupon left short of cash: '
        'the platform owes the restaurant the bonus too', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            money: bonusMoney({
              'order_total': 1270,
              'system_funded_discount': 762,
              'coupon_discount': 762,
              'amount_before_rounding': 508,
              'customer_payment': 510,
              'system_commission': 134,
              'driver_target': 96,
              'driver_allocation': 96,
              'restaurant_allocation': 412,
              'driver_keeps': 96,
              'driver_to_restaurant': 414,
              'system_owes_restaurant': 666,
              'system_result': -666,
            }),
          ),
        ),
      );

      for (final (label, amount) in [
        (en.moneyCommissionCollected, '0 DZD'),
        (en.moneyCommissionAbsorbedByCouponsAndBonus, '134 DZD'),
        (en.moneyPlatformCoupons, '−762 DZD'),
        (en.moneyDriverBonus, '−40 DZD'),
        (en.moneyRoundingIncome, '+2 DZD'),
        (en.moneyOrderResult, '−666 DZD'),
        (en.moneyCollected, '510 DZD'),
        (en.moneyDriverKeeps, '96 DZD'),
        (en.moneyDriverToRestaurant, '414 DZD'),
        (en.moneyHeldForPlatform, '0 DZD'),
        (en.moneyPayableToRestaurantBefore, '668 DZD'),
        (en.moneyRoundingApplied, '−2 DZD'),
        (en.moneyPayableToRestaurant, '666 DZD'),
        (en.moneyOwedByDriver, '0 DZD'),
      ]) {
        await expectLine(tester, label, amount);
      }
    });

    // The calculator's figures since 2026-12-23: 60 % off 1,200 of dishes and
    // a fee of 70, the restaurant owing its own commission
    testWidgets('a commission the restaurant owes itself: owed to the platform, '
        'not cash the driver holds', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            money: orderMoneyJson(
              overrides: {
                'food_subtotal': 1200,
                'order_total': 1270,
                'system_funded_discount': 762,
                'coupon_discount': 762,
                'amount_before_rounding': 508,
                'customer_payment': 510,
                'restaurant_rate': 10,
                'restaurant_commission_base': 1200,
                'restaurant_commission': 120,
                'restaurant_net': 1080,
                'system_commission': 134,
                'restaurant_target': 1200,
                'restaurant_allocation': 438,
                'commission_collected': 134,
                'driver_to_restaurant': 440,
                'driver_holds_for_system': 14,
                'driver_owes_system': 14,
                'restaurant_owes_system': 120,
                'system_owes_restaurant': 760,
                'system_result': -626,
              },
            ),
          ),
        ),
      );

      for (final (label, amount) in [
        ('Commission owed to the platform', '134 DZD'),
        (en.moneyOrderResult, '−626 DZD'),
        (en.moneyHeldForPlatform, '14 DZD'),
        (en.moneyPayableToRestaurant, '760 DZD'),
        (en.moneyOwedByDriver, '14 DZD'),
        (en.moneyOwedByRestaurant, '120 DZD'),
      ]) {
        await expectLine(tester, label, amount);
      }
      expect(find.text(en.moneyCommissionAbsorbed), findsNothing);
    });

    // The owner's decision, 2026-12-25: it explains the driver's commission,
    // taken on it too, and what the driver hands over
    for (final (storeType, label) in [
      ('restaurant', 'Added by the restaurant for the driver'),
      ('store', 'Added by the store for the driver'),
    ]) {
      testWidgets('a part of the delivery the $storeType pays: said with its '
          'amount, before any driver took it too', (tester) async {
        final order = managerOrderJson(storeType: storeType);
        await pump(
          tester,
          state: shown(
            detailsOf(
              order: order,
              money: orderMoneyJson(overrides: {'restaurant_added': 50}),
            ),
          ),
        );
        await expectLine(tester, label, '50 DZD');

        states.add(
          shown(
            detailsOf(
              order: order,
              money: orderMoneyJson(
                overrides: {
                  for (final name in driverFiguresOfMoney) name: null,
                  'restaurant_added': 50,
                  'settled_at': null,
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(en.moneyWaitsForDriver), findsOneWidget);
        await expectLine(tester, label, '50 DZD');

        states.add(shown(detailsOf(order: order, money: orderMoneyJson())));
        await tester.pumpAndSettle();
        expect(find.text(label), findsNothing);
      });
    }

    testWidgets('a delivery no driver took yet: the cash waits for one', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            money: orderMoneyJson(
              overrides: {
                for (final name in driverFiguresOfMoney) name: null,
                'settled_at': null,
              },
            ),
          ),
        ),
      );

      await expectLine(tester, en.moneyRestaurantCommission('8'), '+28 DZD');
      await expectLine(tester, en.moneyPlatformCoupons, '−252 DZD');
      await expectLine(tester, en.moneyRoundingIncome, '+2 DZD');
      expect(find.text(en.moneyWaitsForDriver), findsOneWidget);
      expect(find.text(en.moneyOrderResult), findsNothing);
      expect(find.textContaining('20%'), findsNothing);
    });

    testWidgets('a takeout: the restaurant keeps its share and holds the '
        'commission for the platform', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(type: 'takeout', driver: null),
            money: orderMoneyJson(
              overrides: {
                'collector': 'restaurant',
                'delivery_fee': 0,
                'order_total': 350,
                'system_funded_discount': 0,
                'coupon_discount': 0,
                'amount_before_rounding': 350,
                'customer_payment': 350,
                'customer_rounding': 0,
                'driver_rate': 0,
                'driver_commission': 0,
                'system_commission': 28,
                'commission_collected': 28,
                'rounding_to_restaurant': 0,
                'driver_keeps': 0,
                'driver_to_restaurant': 0,
                'restaurant_keeps': 322,
                'restaurant_holds_for_system': 28,
                'restaurant_owes_system': 28,
                'system_owes_restaurant': 0,
                'system_result': 28,
              },
            ),
          ),
        ),
      );

      await expectLine(tester, en.moneyCommissionCollected, '28 DZD');
      await expectLine(tester, en.moneyOrderResult, '+28 DZD');
      await expectLine(tester, en.moneyRestaurantKeeps, '322 DZD');
      await expectLine(tester, en.moneyHeldForPlatform, '28 DZD');
      await expectLine(tester, en.moneyPayableToRestaurant, '0 DZD');
      await expectLine(tester, en.moneyOwedByRestaurant, '28 DZD');
      for (final driverLine in [
        en.moneyDriverCommission('0'),
        en.moneyDriverKeeps,
        en.moneyPayableToDriver,
        en.moneyOwedByDriver,
        en.moneyCommissionAbsorbed,
      ]) {
        expect(find.text(driverLine), findsNothing, reason: driverLine);
      }
    });

    testWidgets('a shop\'s settlement names the store, whoever collected the '
        'cash', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            order: managerOrderJson(storeType: 'store'),
            money: orderMoneyJson(overrides: {'restaurant_owes_system': 28}),
          ),
        ),
      );

      for (final (label, amount) in [
        (en.moneyStoreCommission('8'), '+28 DZD'),
        (en.moneyDriverToStore, '114 DZD'),
        (en.moneyPayableToStoreBefore, '210 DZD'),
        (en.moneyPayableToStore, '208 DZD'),
        (en.moneyOwedByStore, '28 DZD'),
      ]) {
        await expectLine(tester, label, amount);
      }

      states.add(
        shown(
          detailsOf(
            order: managerOrderJson(
              storeType: 'store',
              type: 'takeout',
              driver: null,
            ),
            money: orderMoneyJson(
              overrides: {'collector': 'restaurant', 'restaurant_keeps': 322},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLine(tester, en.moneyStoreKeeps, '322 DZD');
    });

    testWidgets('a settlement the manager reversed says so', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            money: orderMoneyJson(
              overrides: {'reversed_at': '2026-12-17T09:00:00+00:00'},
            ),
          ),
        ),
      );

      await scrollTo(
        tester,
        find.text(en.moneyReversedAt(at('2026-12-17T09:00:00+00:00'))),
      );
    });

    testWidgets('not delivered yet: the rates fixed, not the amounts', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            commission: const {
              'order_percentage': '12.50',
              'order_amount': null,
              'delivery_percentage': null,
              'delivery_amount': null,
            },
          ),
        ),
      );

      await scrollTo(tester, find.text(en.platformShareOfDishes('12.5')));
      expect(find.text('—'), findsOneWidget);
      expect(
        find.textContaining(
          en.platformShareOfDelivery('0').replaceAll('(0%)', '').trim(),
        ),
        findsNothing,
        reason: 'no driver took it: no rate on the delivery fee',
      );
    });

    testWidgets('a takeout has no driver and no delivery fee', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(order: managerOrderJson(type: 'takeout', driver: null)),
        ),
      );

      await scrollTo(tester, find.text(en.orderPayment));
      expect(find.text(en.deliveryFee), findsNothing);
      expect(find.text(en.orderNoDriverYet), findsNothing);
    });
  });

  testWidgets('while it is read, it waits', (tester) async {
    await pump(tester, state: const OrdersState(), settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('that cannot be read: says why, and tries again', (
    tester,
  ) async {
    await pump(
      tester,
      state: const OrdersState(
        detailsStatus: OrdersStatus.error,
        detailsError: 'Network connection error',
      ),
    );

    expect(find.text(en.errorConnectionError), findsOneWidget);
    await tester.tap(find.text(en.retry));
    await tester.pump();

    expect(added(), [const LoadOrderDetailsEvent(41)]);
  });

  testWidgets('pulled, it is read again', (tester) async {
    await pump(tester);

    await tester.fling(
      find.text(en.orderNumber('K7R3X')),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(added(), [const LoadOrderDetailsEvent(41)]);
  });

  final busy = detailsOf(
    missingItems: [
      {
        'name': 'Chocolat noir de couverture 70 % en pistoles (1 kg)',
        'quantity': 12,
      },
    ],
    originalTotalAmount: 118500,
    order: managerOrderJson(
      status: 'cancelled_by_operator',
      customerName: 'Abdelkader Benmohamed-Boumediene',
      restaurant: {
        'id': 3,
        'name': 'Pizzeria Le Phare du Port d\'Alger',
        'phone': '+213555000111',
        'address': '12 rue Didouche Mourad, Alger-Centre',
      },
      scheduledFor: '2026-10-01T18:30:00.000000Z',
      coupons: [
        {'code': 'BIENVENUE2026', 'amount': 150, 'target': 'subtotal'},
        {
          'code': 'LOYAL-1A2B3C4D',
          'amount': 200,
          'target': 'subtotal',
          'issuer': 'loyalty',
        },
        {'code': 'LIVRAISONOFFERTE', 'amount': 100, 'target': 'delivery_fee'},
        {'code': 'GRANDEFETE2026', 'amount': 133.25, 'target': 'final_total'},
      ],
      birthdayGift: 115,
      rounding: 1.25,
      deliveryFeeRain: 35,
      slotPricePerMeter: 0.0125,
      deliveryFeeAdded: 100,
      reason: 'The restaurant was closed for the holiday',
    ),
    money: orderMoneyJson(
      overrides: {
        'customer_rounding': 3.75,
        'rounding_to_driver': 1.25,
        'rounding_to_restaurant': 2.5,
        'system_owes_driver': 10,
        'driver_bonus': 40,
        'restaurant_added': 50,
        'reversed_at': '2026-12-17T09:00:00+00:00',
      },
    ),
    timeline: [
      ...deliveredTimelineJson(),
      orderStepJson(
        'driver_gave_back',
        '2026-09-30T11:05:00Z',
        role: 'driver',
        name: 'Karim',
        reason: 'The customer was not answering the phone',
        notes: 'Waited ten minutes at the door',
      ),
      orderStepJson('opened_to_all', '2026-09-30T11:10:00Z'),
      orderStepJson(
        'fee_added',
        '2026-09-30T11:15:00Z',
        role: 'customer',
        name: 'Abdelkader Benmohamed-Boumediene',
        amount: 100,
      ),
      orderStepJson(
        'no_driver_alert',
        '2026-09-30T11:20:00Z',
      ),
      orderStepJson(
        'prepare_again',
        '2026-09-30T11:30:00Z',
        role: 'operator',
        name: 'Nadia Belkacem',
      ),
    ],
  );

  // Everything a shop's order may show: every coupon, both sides owed, what
  // was missing, each step a shop takes
  final ofAShop = detailsOf(
    ifItemMissing: 'cancel',
    missingItems: [
      {
        'name': 'Chocolat noir de couverture 70 % en pistoles (1 kg)',
        'quantity': 12,
      },
    ],
    originalTotalAmount: 118500,
    order: managerOrderJson(
      status: 'restaurant_rejected',
      storeType: 'store',
      restaurant: {
        'id': 9,
        'name': 'Supérette Le Phare du Port d\'Alger',
        'phone': '+213555000111',
        'address': '12 rue Didouche Mourad, Alger-Centre',
      },
      coupons: [
        {'code': 'BIENVENUE2026', 'amount': 150, 'target': 'subtotal'},
        {'code': 'GRANDEFETE2026', 'amount': 133.25, 'target': 'final_total'},
      ],
      reason: 'Closed for the holiday',
    ),
    money: orderMoneyJson(
      overrides: {
        'restaurant_owes_system': 28,
        'driver_bonus': 40,
        'restaurant_added': 50,
      },
    ),
    timeline: [
      ...deliveredTimelineJson(),
      for (final type in [
        'restaurant_rejected',
        'restaurant_cancelled',
        'prepare_again',
      ])
        orderStepJson(
          type,
          '2026-09-30T11:30:00Z',
          role: 'restaurant',
          name: 'Supérette Le Phare du Port d\'Alger',
        ),
    ],
  );

  for (final language in ['en', 'fr', 'ar']) {
    testWidgets('a shop\'s order speaks of no restaurant and no dish, and fits '
        'a phone, in $language', (tester) async {
      await pump(tester, state: shown(ofAShop), locale: Locale(language));

      final texts = <String>{};
      for (var i = 0; i < 14; i++) {
        texts.addAll([
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            ?text.data,
        ]);
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final l10n = lookupAppLocalizations(Locale(language));
      expect(
        texts,
        containsAll([l10n.orderTimeline, l10n.orderPayment]),
        reason: 'read from its top to its end',
      );
      expect(texts.where(aboutARestaurant.hasMatch), isEmpty);
    });
  }

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('it fits a phone in ${locale.languageCode}', (tester) async {
      await pump(tester, state: shown(busy), locale: locale);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, state: shown(busy), themeMode: ThemeMode.dark);
    expectReadable(tester);

    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
      expectReadable(tester);
    }
  });
}
