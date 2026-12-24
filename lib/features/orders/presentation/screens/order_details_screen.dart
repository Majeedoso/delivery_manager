import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/phone_text.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_card.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_settlement.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_timeline.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

/// One order, whole (the owner's ask, 2026-12-09): what became of it, its
/// timeline from the checkout on, who placed, prepared and carried it, its
/// dishes, what it cost and the platform's shares, and how it was paid.
class OrderDetailsScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  static const _orange = ThemeColors.brandOrange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    void load() =>
        context.read<OrdersBloc>().add(LoadOrderDetailsEvent(orderId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderDetails),
        backgroundColor: isDark ? Colors.black : _orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) => switch ((
          state.detailsStatus,
          state.details,
        )) {
          (OrdersStatus.loaded, final details?) => RefreshIndicator(
            color: _orange,
            onRefresh: () async => load(),
            child: _Details(details: details),
          ),
          (OrdersStatus.error, _) => OrdersFailure(
            message: state.detailsError ?? '',
            onRetry: load,
          ),
          _ => const Center(child: CircularProgressIndicator(color: _orange)),
        },
      ),
    );
  }
}

class _Details extends StatelessWidget {
  final OrderDetails details;

  const _Details({required this.details});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final order = details.order;
    final commission = details.commission;
    final delivery = order.type == 'delivery';
    final driver = order.driver ?? order.previousDriver;

    return ListView(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 3.h),
      children: [
        _Section(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.orderNumber(order.number),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SizedBox(width: 2.w),
                OrderPill(
                  icon: orderTypeIcon(order.type),
                  label: orderTypeLabel(
                    l10n,
                    order.type,
                    isStore: order.isStore,
                  ),
                ),
              ],
            ),
            if (order.scheduledFor case final time?) ...[
              SizedBox(height: 1.h),
              OrderPill(
                icon: Icons.schedule_outlined,
                label: l10n.orderScheduledFor(orderTime(time)),
              ),
            ],
            OrderInfoRow(
              icon: Icons.event_outlined,
              text: orderTime(order.placedAt),
            ),
            if (order.reason case final reason?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${l10n.rejectionReason}: $reason',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OrderStatusBadge(order: order),
          ],
        ),
        _Section(
          title: l10n.orderTimeline,
          children: [
            OrderTimeline(
              steps: details.timeline,
              type: order.type,
              isStore: order.isStore,
            ),
          ],
        ),
        _Section(
          title: l10n.customer,
          children: [
            OrderInfoRow(icon: Icons.person_outline, text: order.customerName),
            if (order.customerPhone.isNotEmpty)
              OrderInfoRow(
                icon: Icons.phone_outlined,
                text: phoneText(order.customerPhone),
              ),
            if (details.customerEmail case final email?)
              OrderInfoRow(icon: Icons.email_outlined, text: email),
            if (delivery)
              OrderInfoRow(icon: Icons.place_outlined, text: details.address),
            if (details.instructions case final instructions?)
              OrderInfoRow(
                icon: Icons.notes_outlined,
                text: '${l10n.orderInstructions}: $instructions',
              ),
          ],
        ),
        if (order.restaurant case final restaurant?)
          _Section(
            title: order.isStore ? l10n.store : l10n.restaurant,
            children: [
              OrderInfoRow(
                icon: Icons.storefront_outlined,
                text: restaurant.name,
              ),
              if (restaurant.phone case final phone?)
                OrderInfoRow(
                  icon: Icons.phone_outlined,
                  text: phoneText(phone),
                ),
              if (restaurant.address case final address?)
                OrderInfoRow(icon: Icons.place_outlined, text: address),
            ],
          ),
        if (delivery)
          _Section(
            title: l10n.driver,
            children: [
              OrderInfoRow(
                icon: Icons.delivery_dining,
                text: switch ((order.driver, order.previousDriver)) {
                  (final current?, _) => current.name,
                  (null, final previous?) => l10n.orderPreviousDriver(
                    previous.name,
                  ),
                  _ => l10n.orderNoDriverYet,
                },
              ),
              if (driver?.phone case final phone?)
                OrderInfoRow(
                  icon: Icons.phone_outlined,
                  text: phoneText(phone),
                ),
            ],
          ),
        if (details.dishes.isNotEmpty || details.missingItems.isNotEmpty)
          _Section(
            title: order.isStore ? l10n.orderProducts : l10n.orderDishes,
            children: [
              for (final dish in details.dishes) _DishLine(dish),
              // What a shop did not have: no longer in the order nor its price
              for (final item in details.missingItems)
                OrderAmount(
                  '${item.quantity} × ${item.name}',
                  l10n.itemNotAvailable,
                  muted: true,
                ),
              ...switch (details.ifItemMissing) {
                IfItemMissing.remove => [
                  OrderInfoRow(
                    icon: Icons.info_outline,
                    text: l10n.ifMissingRemoveIt,
                  ),
                ],
                IfItemMissing.cancel => [
                  OrderInfoRow(
                    icon: Icons.warning_amber,
                    text: l10n.ifMissingCancelOrder,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ],
                null => const [],
              },
            ],
          ),
        _Section(
          title: l10n.orderPrice,
          children: [
            OrderPriceSteps(order: order),
            if (details.originalTotalAmount case final total?)
              OrderAmount(
                l10n.totalWhenOrdered,
                orderMoney(l10n, total),
                muted: true,
              ),
            // The rates fixed on the order; the amounts once it is delivered.
            // An order placed since 2026-12-16 says them in its settlement
            if (details.money == null &&
                commission.dishesPercentage != null)
              OrderAmount(
                l10n.platformShareOfDishes(
                  percentText(commission.dishesPercentage!),
                ),
                commission.dishesAmount == null
                    ? '—'
                    : orderMoney(l10n, commission.dishesAmount!),
              ),
            if (details.money == null &&
                commission.deliveryPercentage != null)
              OrderAmount(
                l10n.platformShareOfDelivery(
                  percentText(commission.deliveryPercentage!),
                ),
                commission.deliveryAmount == null
                    ? '—'
                    : orderMoney(l10n, commission.deliveryAmount!),
              ),
          ],
        ),
        if (details.money case final money?)
          _Section(
            title: l10n.orderSettlement,
            children: [
              OrderSettlementLines(money: money, isStore: order.isStore),
            ],
          ),
        _Section(
          title: l10n.orderPayment,
          children: [
            OrderInfoRow(
              icon: Icons.payments_outlined,
              text: orderPaymentLabel(l10n, order),
            ),
          ],
        ),
      ],
    );
  }
}

/// A card of the page, under its title.
class _Section extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const _Section({this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.fromLTRB(4.w, 3.5.w, 4.w, 4.w),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?) ...[
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
          ],
          ...children,
        ],
      ),
    );
  }
}

class _DishLine extends StatelessWidget {
  final OrderDish dish;

  const _DishLine(this.dish);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final options = dishOptionChanges(l10n, dish);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderAmount(
            '${dish.quantity} × ${dish.name}',
            orderMoney(l10n, dish.total),
            bold: true,
          ),
          if (options.isNotEmpty)
            Text(
              options,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (dish.instructions case final instructions?)
            Text(
              instructions,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}
