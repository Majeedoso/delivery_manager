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
  }) => OrderDetailsModel.fromJson(
    orderDetailsJson(
      order: order,
      timeline: timeline,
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
        {'code': 'GRANDEFETE2026', 'amount': 135, 'target': 'final_total'},
      ],
      birthdayGift: 115,
      reason: 'The restaurant was closed for the holiday',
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
