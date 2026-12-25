import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// An order's status in the manager's language, worded as the operator and
/// restaurant apps word it: a takeout or dine-in order is handed over or
/// served, not delivered; a shop's ([isStore]) names the store. A status the
/// app does not know keeps the server's name.
String orderStatusLabel(
  AppLocalizations l10n,
  String status, {
  String? type,
  bool isStore = false,
}) =>
    switch (status) {
      'pending_verification' => l10n.orderStatusPendingVerification,
      'operator_confirmed' =>
        isStore
            ? l10n.orderStatusWaitingForStore
            : l10n.orderStatusWaitingForRestaurant,
      'operator_rejected' => l10n.orderStatusRefusedByOperator,
      'restaurant_confirmed' =>
        isStore
            ? l10n.orderStatusAcceptedByStore
            : l10n.orderStatusAcceptedByRestaurant,
      'restaurant_rejected' =>
        isStore
            ? l10n.orderStatusRefusedByStore
            : l10n.orderStatusRefusedByRestaurant,
      'preparing' => l10n.orderStatusPreparing,
      'ready_for_pickup' => l10n.orderStatusReady,
      'driver_assigned' => l10n.orderStatusDriverAssigned,
      'picked_up' => l10n.orderStatusPickedUp,
      'on_delivery' => l10n.orderStatusOnItsWay,
      'driver_arrived' => l10n.orderStatusDriverAtDoor,
      'delivered' => switch (type) {
        'takeout' => l10n.orderStatusHandedToCustomer,
        'dine_in' => l10n.orderStatusServed,
        _ => l10n.orderStatusDelivered,
      },
      'cancelled_by_customer' => l10n.orderStatusCancelledByCustomer,
      'cancelled_by_operator' => l10n.orderStatusCancelledByOperator,
      'cancelled_by_manager' => l10n.orderStatusCancelledByManager,
      'refunded' => l10n.orderStatusRefunded,
      _ => status,
    };

/// The color of a status, as the restaurant app's cards: green done or
/// ready, purple on the road, orange in the kitchen, red refused or
/// cancelled, grey waiting.
MaterialColor orderStatusColor(String status) => switch (status) {
  'delivered' || 'ready_for_pickup' => Colors.green,
  'picked_up' || 'on_delivery' || 'driver_arrived' => Colors.purple,
  'restaurant_confirmed' || 'preparing' => Colors.orange,
  'operator_rejected' ||
  'restaurant_rejected' ||
  'cancelled_by_customer' ||
  'cancelled_by_operator' ||
  'cancelled_by_manager' ||
  'refunded' => Colors.red,
  _ => Colors.grey,
};

IconData orderStatusIcon(String status, {bool isStore = false}) =>
    switch (status) {
  'delivered' => Icons.done_all,
  'ready_for_pickup' => Icons.check_circle,
  'picked_up' || 'on_delivery' || 'driver_arrived' => Icons.local_shipping,
  'restaurant_confirmed' ||
  'preparing' => isStore ? Icons.storefront : Icons.restaurant,
  'operator_rejected' ||
  'restaurant_rejected' ||
  'cancelled_by_customer' ||
  'cancelled_by_operator' ||
  'cancelled_by_manager' ||
  'refunded' => Icons.cancel,
  _ => Icons.info,
};

String orderGroupLabel(AppLocalizations l10n, OrderGroup group) =>
    switch (group) {
      OrderGroup.all => l10n.orderGroupAll,
      OrderGroup.current => l10n.orderGroupCurrent,
      OrderGroup.finished => l10n.orderGroupFinished,
      OrderGroup.rejected => l10n.orderGroupRejected,
      OrderGroup.cancelled => l10n.orderGroupCancelled,
    };

String orderTypeLabel(
  AppLocalizations l10n,
  String type, {
  bool isStore = false,
}) => switch (type) {
  'takeout' => isStore ? l10n.storePickup : l10n.orderTypeTakeout,
  'dine_in' => l10n.orderTypeDineIn,
  _ => l10n.orderTypeDelivery,
};

IconData orderTypeIcon(String type) => switch (type) {
  'takeout' => Icons.shopping_bag_outlined,
  'dine_in' => Icons.restaurant_outlined,
  _ => Icons.delivery_dining,
};

/// How the order is paid, and whether it is: "Cash · Paid".
String orderPaymentLabel(AppLocalizations l10n, ManagerOrder order) {
  final method = order.paymentMethod == 'cash'
      ? l10n.paymentCash
      : order.paymentMethod;
  final status = switch (order.paymentStatus) {
    'paid' => l10n.paymentPaid,
    'failed' => l10n.paymentFailed,
    'refunded' => l10n.orderStatusRefunded,
    _ => l10n.paymentNotPaidYet,
  };
  return '$method · $status';
}

/// A step of the order's timeline in the manager's language.
String orderStepLabel(
  AppLocalizations l10n,
  OrderStep step,
  String type, {
  bool isStore = false,
}) =>
    switch (step.type) {
      'placed' => l10n.stepPlaced,
      'auto_confirmed' => l10n.stepAutoConfirmed,
      'operator_confirmed' => l10n.stepOperatorConfirmed,
      'operator_rejected' => l10n.orderStatusRefusedByOperator,
      'received_by_restaurant' =>
        isStore ? l10n.stepReceivedByStore : l10n.stepReceivedByRestaurant,
      'restaurant_accepted' =>
        isStore
            ? l10n.orderStatusAcceptedByStore
            : l10n.orderStatusAcceptedByRestaurant,
      'restaurant_rejected' =>
        isStore
            ? l10n.orderStatusRefusedByStore
            : l10n.orderStatusRefusedByRestaurant,
      'restaurant_cancelled' =>
        isStore
            ? l10n.orderStatusCancelledByStore
            : l10n.orderStatusCancelledByRestaurant,
      'prepare_again' =>
        isStore ? l10n.stepStorePrepareAgain : l10n.stepPrepareAgain,
      'preparing' => l10n.stepPreparing,
      'ready' => l10n.orderStatusReady,
      'driver_assigned' => switch (step.driver) {
        final driver? => l10n.stepDriverAssigned(driver),
        null => l10n.orderStatusDriverAssigned,
      },
      'driver_declined' => l10n.stepDriverDeclined,
      'driver_gave_back' => l10n.stepDriverGaveBack,
      'resent_to_pool' => l10n.stepResentToPool,
      'no_driver_alert' => l10n.stepNoDriverAlert,
      'opened_to_all' => l10n.stepOpenedToAll,
      'fee_added' => l10n.stepFeeAdded(orderMoney(l10n, step.amount ?? 0)),
      // Their status says which (a cancellation, who cancelled)
      'picked_up' ||
      'on_delivery' ||
      'driver_arrived' ||
      'delivered' ||
      'cancelled' ||
      'refunded' => orderStatusLabel(
        l10n,
        step.status ?? step.type,
        type: type,
        isStore: isStore,
      ),
      _ => l10n.stepStatusChanged(
        orderStatusLabel(
          l10n,
          step.status ?? '',
          type: type,
          isStore: isStore,
        ),
      ),
    };

/// Who took a step: "Operator: Nadia", "Manager"; null for the system.
String? orderStepActor(
  AppLocalizations l10n,
  OrderStep step, {
  bool isStore = false,
}) {
  final role = switch (step.byRole) {
    'customer' => l10n.customer,
    'restaurant' => isStore ? l10n.store : l10n.restaurant,
    'operator' => l10n.operator,
    'driver' => l10n.driver,
    'manager' => l10n.manager,
    _ => null,
  };
  if (role == null) return step.byName;
  return step.byName == null ? role : '$role: ${step.byName}';
}

/// A dish's options the customer changed, as the restaurant reads them:
/// "No Olives, Extra Cheese". An option left as it is says nothing.
String dishOptionChanges(AppLocalizations l10n, OrderDish dish) => [
  for (final option in dish.options)
    if (option.state != option.defaultState)
      switch (option.state) {
        'no' => l10n.dishOptionNo(option.name),
        'extra' => l10n.dishOptionExtra(option.name),
        _ =>
          option.defaultState == 'extra'
              ? l10n.dishOptionRegular(option.name)
              : l10n.dishOptionWith(option.name),
      },
].join(', ');

/// What the customer pays, step by step, as the checkout counts it (the
/// owner's ask, 2026-12-12): the dishes, their coupons, the loyalty points (a
/// coupon on the dishes), the delivery fee, its coupons, the coupons on the
/// whole order, then the birthday gift, and what rounding the payment up to
/// 5 DZD added. Each discount names its codes and is followed by the total it
/// leaves; the last total is the net total, what the customer was charged. A
/// line: its label, its amount, whether it is a total, and a discount's codes
/// (under the delivery fee, where it came from: the hour slot, the rain, what
/// the customer added to find a driver).
List<(String, String, bool, String?)> orderPriceSteps(
  AppLocalizations l10n,
  ManagerOrder order,
) {
  final price = order.price;
  // Counted in centimes, so that the discounts' centimes add up exactly
  int centimes(num dinars) => (dinars * 100).round();
  String money(int centimes) => orderMoney(l10n, centimes / 100);
  var total = centimes(price.dishes);
  final isStore = order.isStore;
  final steps = <(String, String, bool, String?)>[
    (
      isStore ? l10n.orderProductsTotal : l10n.orderDishesTotal,
      money(total),
      false,
      null,
    ),
  ];
  void takeOff(String label, String totalAfter, bool Function(OrderCoupon) on) {
    final coupons = price.coupons.where(on).toList();
    if (coupons.isEmpty) return;
    final amount = coupons.fold(0, (sum, coupon) => sum + centimes(coupon.amount));
    total -= amount;
    steps
      ..add((
        label,
        '−${money(amount)}',
        false,
        coupons.map((coupon) => coupon.code).join(', '),
      ))
      ..add((totalAfter, money(total), true, null));
  }

  takeOff(
    isStore ? l10n.orderProductsDiscount : l10n.orderDishesDiscount,
    isStore
        ? l10n.orderTotalAfterProductsDiscount
        : l10n.orderTotalAfterDishesDiscount,
    (coupon) => coupon.target == 'subtotal' && coupon.issuer != 'loyalty',
  );
  takeOff(
    l10n.orderLoyaltyDiscount,
    l10n.orderTotalAfterLoyaltyDiscount,
    (coupon) => coupon.target == 'subtotal' && coupon.issuer == 'loyalty',
  );
  if (order.type == 'delivery') {
    total += centimes(price.deliveryFee);
    final slotPrice = price.slotPricePerMeter;
    final origins = [
      if (slotPrice != null)
        l10n.orderFeeHourPrice(
          l10n.feeSessionPriceText(
            slotPrice == slotPrice.truncate()
                ? '${slotPrice.truncate()}'
                : '$slotPrice',
            l10n.currency,
          ),
        ),
      if (price.deliveryFeeRain > 0)
        l10n.orderFeeRain(
          l10n.rainExtra('${price.deliveryFeeRain}', l10n.currency),
        ),
      if (price.deliveryFeeAdded > 0)
        l10n.orderFeeAdded(orderMoney(l10n, price.deliveryFeeAdded)),
    ];
    steps.add((
      l10n.deliveryFee,
      orderMoney(l10n, price.deliveryFee),
      false,
      origins.isEmpty ? null : origins.join(' · '),
    ));
  }
  takeOff(
    l10n.orderDeliveryDiscount,
    l10n.orderTotalAfterDeliveryDiscount,
    (coupon) => coupon.target == 'delivery_fee',
  );
  takeOff(
    l10n.orderWholeOrderDiscount,
    l10n.orderTotalAfterWholeOrderDiscount,
    (coupon) => coupon.target == 'final_total',
  );
  if (price.birthdayGift > 0) {
    steps.add((
      l10n.orderBirthdayGift,
      '−${orderMoney(l10n, price.birthdayGift)}',
      false,
      null,
    ));
  }
  if (price.rounding > 0) {
    steps.add((
      l10n.roundedUpTo5,
      '+${orderMoney(l10n, price.rounding)}',
      false,
      null,
    ));
  }
  // The total the last discount leaves is the net total: said once
  if (steps.last.$3) steps.removeLast();
  return [
    ...steps,
    (l10n.orderNetTotal, orderMoney(l10n, price.total), true, null),
  ];
}

/// An amount in dinars, without cents when it has none: "1600 DZD".
String orderMoney(AppLocalizations l10n, num amount) {
  final text = amount == amount.roundToDouble()
      ? '${amount.round()}'
      : amount.toStringAsFixed(2);
  return '$text ${l10n.currency}';
}

/// A moment, as the restaurant's cards write it: "15/1/2026 9:05".
String orderTime(DateTime time) =>
    '${time.day}/${time.month}/${time.year} '
    '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
