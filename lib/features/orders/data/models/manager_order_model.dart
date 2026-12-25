import 'package:delivery_manager/core/utils/server_time.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';

/// A number as the server may send it: a number, or MySQL's decimal as a
/// string ("10.00").
double? _number(Object? value) =>
    value == null ? null : double.tryParse('$value');

int _amount(Object? value) => _number(value)?.round() ?? 0;

/// An amount with its centimes: a whole one as an int, so 250.0 reads "250".
num _exact(Object? value) {
  final number = _number(value) ?? 0;
  return number == number.roundToDouble() ? number.round() : number;
}

/// The order's money as `money` sends it: null for an order placed before
/// 2026-12-16.
OrderMoney? _money(Object? json) => json is Map<String, dynamic>
    ? OrderMoney(
        collector: json['collector'] as String? ?? 'driver',
        amounts: {
          for (final MapEntry(:key, :value) in json.entries)
            if (!const {'collector', 'settled_at', 'reversed_at'}.contains(key))
              key: value == null ? null : _exact(value),
        },
        settledAt: tryParseServerTime(json['settled_at']),
        reversedAt: tryParseServerTime(json['reversed_at']),
      )
    : null;

/// A text the server may leave empty.
String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

OrderContact? _contact(Object? json) => json is Map<String, dynamic>
    ? OrderContact(
        name: json['name'] as String? ?? '',
        phone: _text(json['phone']),
        address: _text(json['address']),
      )
    : null;

/// An order as `/manager/orders` lists it.
class ManagerOrderModel extends ManagerOrder {
  const ManagerOrderModel({
    required super.id,
    required super.number,
    required super.status,
    required super.type,
    required super.paymentMethod,
    required super.paymentStatus,
    required super.placedAt,
    super.scheduledFor,
    required super.customerName,
    required super.customerPhone,
    super.restaurant,
    super.isStore,
    super.driver,
    super.previousDriver,
    super.operator,
    required super.price,
    super.reason,
  });

  factory ManagerOrderModel.fromJson(Map<String, dynamic> json) {
    final price = json['price_breakdown'] as Map<String, dynamic>? ?? const {};
    final restaurant = json['restaurant'];
    final operator = json['operator'];
    return ManagerOrderModel(
      id: json['id'] as int,
      number: '${json['order_number'] ?? json['id']}',
      status: json['status'] as String? ?? '',
      type: json['delivery_method'] as String? ?? 'delivery',
      paymentMethod: json['payment_method'] as String? ?? 'cash',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      placedAt: tryParseServerTime(json['created_at']) ?? DateTime(2020),
      scheduledFor: tryParseServerTime(json['scheduled_for']),
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      restaurant: _contact(restaurant),
      isStore: restaurant is Map && restaurant['store_type'] == 'store',
      driver: _contact(json['driver']),
      previousDriver: _contact(json['previous_driver']),
      operator: operator is Map<String, dynamic>
          ? OrderOperator(
              name: _text(operator['name']),
              refused: operator['decision'] == 'rejected',
            )
          : null,
      price: OrderPrice(
        dishes: _amount(price['subtotal']),
        coupons: [
          for (final coupon in price['coupons'] as List? ?? const [])
            if (coupon is Map)
              OrderCoupon(
                code: '${coupon['code'] ?? ''}',
                amount: _exact(coupon['amount']),
                target: '${coupon['target'] ?? 'subtotal'}',
                issuer: _text(coupon['issuer']),
              ),
        ],
        birthdayGift: _exact(price['birthday_gift']),
        deliveryFee: _amount(price['delivery_fee']),
        deliveryFeeRain: _amount(price['delivery_fee_rain']),
        slotPricePerMeter: _number(price['delivery_slot_price_per_meter']),
        deliveryFeeAdded: _amount(json['delivery_fee_added']),
        rounding: _exact(price['rounding']),
        total: _amount(price['total']),
      ),
      reason: _text(json['rejection_reason']),
    );
  }
}

/// An order as `/manager/orders/{id}` sends it, whole.
class OrderDetailsModel extends OrderDetails {
  const OrderDetailsModel({
    required super.order,
    super.customerEmail,
    required super.address,
    super.instructions,
    super.dishes,
    super.ifItemMissing,
    super.missingItems,
    super.originalTotalAmount,
    super.commission,
    super.money,
    super.timeline,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map<String, dynamic>? ?? const {};
    final commission = json['commission'] as Map<String, dynamic>? ?? const {};
    return OrderDetailsModel(
      order: ManagerOrderModel.fromJson(json),
      customerEmail: _text(customer['email']),
      address: _text(customer['address']) ?? '-',
      instructions: _text(customer['instructions']),
      dishes: [
        for (final item in json['items'] as List? ?? const [])
          if (item is Map<String, dynamic>)
            OrderDish(
              name: item['name'] as String? ?? '',
              quantity: _number(item['quantity'])?.toInt() ?? 1,
              total: _number(item['total_price']) ?? 0,
              options: [
                for (final option
                    in item['selected_options'] as List? ?? const [])
                  if (option is Map &&
                      option['name'] is String &&
                      option['state'] is String)
                    DishOption(
                      name: option['name'] as String,
                      state: option['state'] as String,
                      defaultState:
                          option['default_state'] as String? ?? 'normal',
                    ),
              ],
              instructions: _text(item['special_instructions']),
            ),
      ],
      ifItemMissing: IfItemMissing.named(json['if_item_missing']),
      missingItems: [
        for (final item in json['missing_items'] as List? ?? const [])
          if (item is Map && item['name'] is String)
            MissingItem(
              name: item['name'] as String,
              quantity: _amount(item['quantity']),
            ),
      ],
      originalTotalAmount: json['original_total_amount'] == null
          ? null
          : _amount(json['original_total_amount']),
      commission: OrderCommission(
        dishesPercentage: _number(commission['order_percentage']),
        dishesAmount: _number(commission['order_amount']),
        deliveryPercentage: _number(commission['delivery_percentage']),
        deliveryAmount: _number(commission['delivery_amount']),
      ),
      money: _money(json['money']),
      timeline: [
        for (final step in json['timeline'] as List? ?? const [])
          if (step is Map<String, dynamic>)
            if (tryParseServerTime(step['at']) case final at?)
              OrderStep(
                type: step['type'] as String? ?? '',
                at: at,
                status: _text(step['status']),
                byRole: _text((step['by'] as Map?)?['role']),
                byName: _text((step['by'] as Map?)?['name']),
                driver: _text(step['driver']),
                reason: _text(step['reason']),
                notes: _text(step['notes']),
                amount: _number(step['amount'])?.toInt(),
              ),
      ],
    );
  }
}

/// A page of `/manager/orders`.
class OrdersPageModel extends OrdersPage {
  const OrdersPageModel({
    required super.orders,
    required super.currentPage,
    required super.hasMore,
  });

  factory OrdersPageModel.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? const {};
    return OrdersPageModel(
      orders: [
        for (final order in json['orders'] as List? ?? const [])
          ManagerOrderModel.fromJson(order as Map<String, dynamic>),
      ],
      currentPage: pagination['current_page'] as int? ?? 1,
      hasMore: pagination['has_more_pages'] as bool? ?? false,
    );
  }
}
