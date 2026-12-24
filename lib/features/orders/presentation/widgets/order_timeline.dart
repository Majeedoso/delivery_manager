import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The steps of an order, oldest first, one under the other on a line: what
/// happened, when, who did it, and why for a refusal, a cancellation or a
/// driver giving it back.
class OrderTimeline extends StatelessWidget {
  final List<OrderStep> steps;

  /// The order's type: a takeout is handed over, not delivered.
  final String type;

  /// Whether a shop sold it: its steps name the store.
  final bool isStore;

  const OrderTimeline({
    super.key,
    required this.steps,
    required this.type,
    this.isStore = false,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < steps.length; i++)
        _Step(
          step: steps[i],
          type: type,
          isStore: isStore,
          last: i == steps.length - 1,
        ),
    ],
  );
}

class _Step extends StatelessWidget {
  final OrderStep step;
  final String type;
  final bool isStore;
  final bool last;

  const _Step({
    required this.step,
    required this.type,
    required this.isStore,
    required this.last,
  });

  /// Red the order ended there, amber something went wrong on the way,
  /// green delivered.
  Color _color(ColorScheme cs) => switch (step.type) {
    'operator_rejected' ||
    'restaurant_rejected' ||
    'restaurant_cancelled' ||
    'cancelled' ||
    'refunded' => Colors.red,
    'driver_declined' ||
    'driver_gave_back' ||
    'no_driver_alert' => Colors.amber.shade700,
    'delivered' => Colors.green,
    _ => cs.primary,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final actor = orderStepActor(l10n, step, isStore: isStore);
    final faint = theme.textTheme.bodyMedium?.copyWith(
      color: cs.onSurfaceVariant,
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _color(cs),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: cs.outlineVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderStepLabel(l10n, step, type, isStore: isStore),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(orderTime(step.at), style: faint),
                  if (actor != null) Text(actor, style: faint),
                  if (step.reason case final reason?)
                    Text(
                      '${l10n.rejectionReason}: $reason',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (step.notes case final notes?)
                    Text(
                      '${l10n.notes}: $notes',
                      style: faint?.copyWith(fontStyle: FontStyle.italic),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
