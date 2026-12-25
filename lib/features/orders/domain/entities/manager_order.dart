import 'package:equatable/equatable.dart';

/// What became of an order, the manager's first filter (the owner's choice,
/// 2026-12-09): on its way, delivered, refused by the operator or the
/// restaurant, cancelled by whoever cancelled it; or every order. The server
/// takes the same names (`status_group`).
enum OrderGroup { all, current, finished, rejected, cancelled }

/// Someone an order names: its restaurant, its driver.
class OrderContact extends Equatable {
  final String name;
  final String? phone;
  final String? address;

  const OrderContact({required this.name, this.phone, this.address});

  @override
  List<Object?> get props => [name, phone, address];
}

/// The operator who let the order through or refused it. [name] is null
/// when nobody knows any more (an older order another operator cancelled).
class OrderOperator extends Equatable {
  final String? name;
  final bool refused;

  const OrderOperator({this.name, required this.refused});

  @override
  List<Object?> get props => [name, refused];
}

/// A coupon taken off an order, in dinars, with its centimes.
class OrderCoupon extends Equatable {
  final String code;
  final num amount;

  /// What it was taken off: `subtotal` (the dishes), `delivery_fee` or
  /// `final_total` (the whole order).
  final String target;

  /// Who made it: `manager`, `restaurant`, or `loyalty` (points the customer
  /// spent).
  final String? issuer;

  const OrderCoupon({
    required this.code,
    required this.amount,
    this.target = 'subtotal',
    this.issuer,
  });

  @override
  List<Object?> get props => [code, amount, target, issuer];
}

/// What the customer pays, in dinars: the dishes, each coupon, the birthday
/// gift, the delivery fee, the rounding and the total.
class OrderPrice extends Equatable {
  final int dishes;
  final List<OrderCoupon> coupons;
  final num birthdayGift;
  final int deliveryFee;

  /// What the rain added to [deliveryFee] (orders placed since 2026-12-17;
  /// 0 without rain, and before).
  final int deliveryFeeRain;

  /// The price per metre of the hour slot the delivery fell in: null outside
  /// the slots (the usual price per metre), and before 2026-12-17.
  final double? slotPricePerMeter;

  /// The part of [deliveryFee] the customer added to find a driver.
  final int deliveryFeeAdded;

  /// What rounding the payment up to the next 5 DZD added (orders placed
  /// since 2026-12-16; 0 before).
  final num rounding;
  final int total;

  const OrderPrice({
    required this.dishes,
    this.coupons = const [],
    this.birthdayGift = 0,
    required this.deliveryFee,
    this.deliveryFeeRain = 0,
    this.slotPricePerMeter,
    this.deliveryFeeAdded = 0,
    this.rounding = 0,
    required this.total,
  });

  @override
  List<Object?> get props => [
    dishes,
    coupons,
    birthdayGift,
    deliveryFee,
    deliveryFeeRain,
    slotPricePerMeter,
    deliveryFeeAdded,
    rounding,
    total,
  ];
}

/// An order as the manager's list shows it.
class ManagerOrder extends Equatable {
  final int id;
  final String number;

  /// The server's status: `delivered`, `cancelled_by_operator`...
  final String status;

  /// `delivery`, `takeout` or `dine_in`.
  final String type;
  final String paymentMethod;

  /// `pending`, `paid`, `failed` or `refunded`.
  final String paymentStatus;
  final DateTime placedAt;
  final DateTime? scheduledFor;

  /// The name and phone on the order: "-" for an erased account.
  final String customerName;
  final String customerPhone;
  final OrderContact? restaurant;

  /// Whether [restaurant] is a shop: its order speaks of the store and its
  /// products.
  final bool isStore;
  final OrderContact? driver;

  /// The last driver who gave it back, while no other has it.
  final OrderContact? previousDriver;

  /// Only when an operator decided: a trusted customer's order had none.
  final OrderOperator? operator;
  final OrderPrice price;

  /// Why it was refused or cancelled.
  final String? reason;

  const ManagerOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.type,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.placedAt,
    this.scheduledFor,
    required this.customerName,
    required this.customerPhone,
    this.restaurant,
    this.isStore = false,
    this.driver,
    this.previousDriver,
    this.operator,
    required this.price,
    this.reason,
  });

  @override
  List<Object?> get props => [
    id,
    number,
    status,
    type,
    paymentMethod,
    paymentStatus,
    placedAt,
    scheduledFor,
    customerName,
    customerPhone,
    restaurant,
    isStore,
    driver,
    previousDriver,
    operator,
    price,
    reason,
  ];
}

/// A dish of the order: [options] are the ones the customer changed, as the
/// restaurant reads them ("No Olives").
class OrderDish extends Equatable {
  final String name;
  final int quantity;
  final double total;
  final List<DishOption> options;
  final String? instructions;

  const OrderDish({
    required this.name,
    required this.quantity,
    required this.total,
    this.options = const [],
    this.instructions,
  });

  @override
  List<Object?> get props => [name, quantity, total, options, instructions];
}

/// What a shop's customer chose at checkout for an item the shop does not
/// have: it leaves the order, or the whole order is cancelled.
enum IfItemMissing {
  remove,
  cancel;

  /// The server's `if_item_missing`: null for a restaurant's order, and for a
  /// choice this app does not know.
  static IfItemMissing? named(Object? serverName) =>
      values.asNameMap()[serverName];
}

/// An item of an order the shop did not have, or how many of it.
class MissingItem extends Equatable {
  final String name;
  final int quantity;

  const MissingItem({required this.name, required this.quantity});

  @override
  List<Object?> get props => [name, quantity];
}

/// An option of a dish: `normal`, `extra` or `no`, and what it is without a
/// change.
class DishOption extends Equatable {
  final String name;
  final String state;
  final String defaultState;

  const DishOption({
    required this.name,
    required this.state,
    this.defaultState = 'normal',
  });

  @override
  List<Object?> get props => [name, state, defaultState];
}

/// The platform's shares as the order keeps them: the rates fixed at
/// checkout (dishes) and when a driver took it (delivery fee), the amounts
/// once it is delivered.
class OrderCommission extends Equatable {
  final double? dishesPercentage;
  final double? dishesAmount;
  final double? deliveryPercentage;
  final double? deliveryAmount;

  const OrderCommission({
    this.dishesPercentage,
    this.dishesAmount,
    this.deliveryPercentage,
    this.deliveryAmount,
  });

  @override
  List<Object?> get props => [
    dishesPercentage,
    dishesAmount,
    deliveryPercentage,
    deliveryAmount,
  ];
}

/// How an order placed since 2026-12-16 shares its money (the owner's spec),
/// as the server keeps it: each figure in dinars under the server's own name
/// (`restaurant_commission`, `system_result`...), the two rates in percent. A
/// delivery's driver figures are null until a driver takes it.
class OrderMoney extends Equatable {
  /// Who collects the customer's cash: `driver`, or `restaurant` (takeout,
  /// dine-in).
  final String collector;
  final Map<String, num?> amounts;
  final DateTime? settledAt;
  final DateTime? reversedAt;

  const OrderMoney({
    required this.collector,
    this.amounts = const {},
    this.settledAt,
    this.reversedAt,
  });

  /// A figure, 0 when there is none.
  num operator [](String name) => amounts[name] ?? 0;

  /// Whether the cash is shared out yet: a delivery waits for its driver.
  bool get isShared => amounts['driver_keeps'] != null;

  @override
  List<Object?> get props => [collector, amounts, settledAt, reversedAt];
}

/// A step of the order's life, as the server tells it: [type] names it
/// (`placed`, `operator_confirmed`, `driver_gave_back`...), [byRole] and
/// [byName] who took it (none: the system), [driver] the driver it was given
/// to.
class OrderStep extends Equatable {
  final String type;
  final DateTime at;

  /// The order's status after it.
  final String? status;
  final String? byRole;
  final String? byName;
  final String? driver;
  final String? reason;
  final String? notes;

  /// In dinars: what the customer added to the delivery fee (`fee_added`).
  final int? amount;

  const OrderStep({
    required this.type,
    required this.at,
    this.status,
    this.byRole,
    this.byName,
    this.driver,
    this.reason,
    this.notes,
    this.amount,
  });

  @override
  List<Object?> get props => [
    type,
    at,
    status,
    byRole,
    byName,
    driver,
    reason,
    notes,
    amount,
  ];
}

/// The whole order: its row, the customer's details, the dishes, the
/// platform's shares and its timeline, oldest first.
class OrderDetails extends Equatable {
  final ManagerOrder order;
  final String? customerEmail;
  final String address;
  final String? instructions;
  final List<OrderDish> dishes;

  /// Null for a restaurant's order.
  final IfItemMissing? ifItemMissing;

  /// What a shop did not have, and the total before (null: it never changed).
  final List<MissingItem> missingItems;
  final int? originalTotalAmount;
  final OrderCommission commission;

  /// Null for an order placed before 2026-12-16.
  final OrderMoney? money;
  final List<OrderStep> timeline;

  const OrderDetails({
    required this.order,
    this.customerEmail,
    required this.address,
    this.instructions,
    this.dishes = const [],
    this.ifItemMissing,
    this.missingItems = const [],
    this.originalTotalAmount,
    this.commission = const OrderCommission(),
    this.money,
    this.timeline = const [],
  });

  @override
  List<Object?> get props => [
    order,
    customerEmail,
    address,
    instructions,
    dishes,
    ifItemMissing,
    missingItems,
    originalTotalAmount,
    commission,
    money,
    timeline,
  ];
}

/// A page of orders, the newest placed first.
class OrdersPage extends Equatable {
  final List<ManagerOrder> orders;
  final int currentPage;
  final bool hasMore;

  const OrdersPage({
    required this.orders,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [orders, currentPage, hasMore];
}

/// The orders asked for: of a [group], placed on the local days [from] to
/// [to] (null: any day); only those with the coupon [couponId], or with a
/// code of the campaign [campaignId].
class OrdersQuery extends Equatable {
  final OrderGroup group;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int? couponId;
  final int? campaignId;

  const OrdersQuery({
    this.group = OrderGroup.all,
    this.from,
    this.to,
    this.page = 1,
    this.couponId,
    this.campaignId,
  });

  OrdersQuery nextPage() => OrdersQuery(
    group: group,
    from: from,
    to: to,
    page: page + 1,
    couponId: couponId,
    campaignId: campaignId,
  );

  @override
  List<Object?> get props => [group, from, to, page, couponId, campaignId];
}
