import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/phone_text.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// An order on the manager's list, on the restaurant app's card: its number
/// and type, who placed, prepared, carried and let it through, what it
/// costs step by step, when it was placed and what became of it. A tap
/// opens it.
class ManagerOrderCard extends StatelessWidget {
  final ManagerOrder order;
  final VoidCallback onTap;

  const ManagerOrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      key: ValueKey('order_${order.id}'),
      margin: const EdgeInsets.only(bottom: 16),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.6),
        ),
      ),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerHigh : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(4.w, 3.5.w, 4.w, 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.orderNumber(order.number),
                        style: theme.textTheme.titleLarge,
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
                SizedBox(height: 1.2.h),
                OrderInfoRow(
                  icon: Icons.person_outline,
                  text: order.customerPhone.isEmpty
                      ? order.customerName
                      : '${order.customerName} · ${phoneText(order.customerPhone)}',
                ),
                if (order.restaurant case final restaurant?)
                  OrderInfoRow(
                    icon: Icons.storefront_outlined,
                    text: restaurant.name,
                  ),
                // A takeout or a dine-in order has no driver
                if (order.type == 'delivery')
                  OrderInfoRow(
                    icon: Icons.delivery_dining,
                    text: switch ((order.driver, order.previousDriver)) {
                      (final driver?, _) => driver.name,
                      (null, final previous?) => l10n.orderPreviousDriver(
                        previous.name,
                      ),
                      _ => l10n.orderNoDriverYet,
                    },
                  ),
                if (order.operator case final operator?)
                  OrderInfoRow(
                    icon: Icons.verified_user_outlined,
                    text: operator.refused
                        ? l10n.orderRefusedByOperator(operator.name ?? '—')
                        : l10n.orderConfirmedByOperator(operator.name ?? '—'),
                  ),
                const SizedBox(height: 12),
                OrderPriceSteps(order: order),
                const SizedBox(height: 8),
                Text(
                  orderPaymentLabel(l10n, order),
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  orderTime(order.placedAt),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                if (order.reason case final reason?) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.rejectionReason}: $reason',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                OrderStatusBadge(order: order),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the customer pays, step by step (orderPriceSteps), the net total
/// under a line: the same on the card and on the order's page.
class OrderPriceSteps extends StatelessWidget {
  final ManagerOrder order;

  const OrderPriceSteps({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final steps = orderPriceSteps(AppLocalizations.of(context)!, order);
    return Column(
      children: [
        for (final (index, (label, amount, total, codes)) in steps.indexed) ...[
          if (index == steps.length - 1) const Divider(height: 16),
          OrderAmount(label, amount, bold: total, note: codes),
        ],
      ],
    );
  }
}

/// A line of money: what, then how much at the end; a [note] (a discount's
/// codes) under it. [muted] for what no longer counts.
class OrderAmount extends StatelessWidget {
  final String label;
  final String amount;
  final bool bold;
  final bool muted;
  final String? note;

  const OrderAmount(
    this.label,
    this.amount, {
    super.key,
    this.bold = false,
    this.muted = false,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: bold ? FontWeight.bold : null,
      color: muted ? theme.colorScheme.onSurfaceVariant : null,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(label, style: style)),
              const SizedBox(width: 12),
              Text(amount, style: style),
            ],
          ),
          // On the whole width: beside the amount a long code broke in two
          if (note case final note?)
            Text(
              note,
              style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

/// A rounded label with its icon: the order's type, its hour.
class OrderPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const OrderPill({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.8.w, vertical: 0.8.h),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16.sp,
            color: isDark ? cs.inversePrimary : cs.primary,
          ),
          SizedBox(width: 1.4.w),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of the card: an icon, then the text.
class OrderInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  /// Null: the card's grey.
  final Color? color;

  const OrderInfoRow({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

/// What became of the order: its status in a tinted box, as the restaurant
/// app's cards show it.
class OrderStatusBadge extends StatelessWidget {
  final ManagerOrder order;

  const OrderStatusBadge({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(order.status);
    final readable = ThemeColors.readable(context, color);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            orderStatusIcon(order.status, isStore: order.isStore),
            color: readable,
          ),
          const SizedBox(width: 8),
          // "Cancelled by the operator" may take two lines on a phone
          Flexible(
            child: Text(
              orderStatusLabel(
                AppLocalizations.of(context)!,
                order.status,
                type: order.type,
                isStore: order.isStore,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: readable, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
