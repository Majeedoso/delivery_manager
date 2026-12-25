import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_card.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The platform's account of an order placed since 2026-12-16 (the owner's
/// spec, its "System Bank"): the commissions earned and the part owed to it,
/// its coupons, the rounding and the order's result; how the cash was shared;
/// then what each side owes, the rounding taken off the platform's debts
/// first.
class OrderSettlementLines extends StatelessWidget {
  final OrderMoney money;

  /// Whether a shop sold it: the lines name the store.
  final bool isStore;

  const OrderSettlementLines({
    super.key,
    required this.money,
    this.isStore = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final m = money;
    final byDriver = m.collector == 'driver';
    String dzd(num amount) => orderMoney(l10n, amount);
    // In centimes, so that 187.6 + 3.75 never writes 191.35000000000002
    num plus(num a, num b) => ((a * 100).round() + (b * 100).round()) / 100;
    String signed(num amount) => amount == 0
        ? dzd(0)
        : amount < 0
        ? '−${dzd(-amount)}'
        : '+${dzd(amount)}';
    String rate(String name) => percentText((m.amounts[name] ?? 0).toDouble());
    final absorbed = plus(m['system_commission'], -m['commission_collected']);

    List<Widget> payable(String before, String owed, num amount, num rounding) => [
      if (rounding > 0) ...[
        OrderAmount(before, dzd(plus(amount, rounding))),
        OrderAmount(l10n.moneyRoundingApplied, '−${dzd(rounding)}'),
      ],
      OrderAmount(owed, dzd(amount), bold: true),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrderAmount(
          isStore
              ? l10n.moneyStoreCommission(rate('restaurant_rate'))
              : l10n.moneyRestaurantCommission(rate('restaurant_rate')),
          '+${dzd(m['restaurant_commission'])}',
        ),
        // Its part of the delivery: the driver's commission is taken on it too,
        // and the driver hands over that much less
        if (m['restaurant_added'] > 0)
          OrderAmount(
            isStore ? l10n.moneyStoreAdded : l10n.moneyRestaurantAdded,
            dzd(m['restaurant_added']),
          ),
        if (byDriver && m.isShared)
          OrderAmount(
            l10n.moneyDriverCommission(rate('driver_rate')),
            '+${dzd(m['driver_commission'])}',
          ),
        if (m.isShared) ...[
          OrderAmount(
            l10n.moneyCommissionCollected,
            dzd(m['commission_collected']),
          ),
          if (absorbed > 0)
            OrderAmount(
              m['driver_bonus'] <= 0
                  ? l10n.moneyCommissionAbsorbed
                  : m['system_funded_discount'] > 0
                  ? l10n.moneyCommissionAbsorbedByCouponsAndBonus
                  : l10n.moneyCommissionAbsorbedByBonus,
              dzd(absorbed),
            ),
        ],
        if (m['system_funded_discount'] > 0)
          OrderAmount(
            l10n.moneyPlatformCoupons,
            '−${dzd(m['system_funded_discount'])}',
          ),
        // An operator's bonus for the driver, paid by the platform
        if (m['driver_bonus'] > 0)
          OrderAmount(l10n.moneyDriverBonus, '−${dzd(m['driver_bonus'])}'),
        if (m['customer_rounding'] > 0)
          OrderAmount(
            l10n.moneyRoundingIncome,
            '+${dzd(m['customer_rounding'])}',
          ),
        if (!m.isShared)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.moneyWaitsForDriver,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else ...[
          OrderAmount(
            l10n.moneyOrderResult,
            signed(m['system_result']),
            bold: true,
          ),
          const Divider(height: 20),
          OrderAmount(l10n.moneyCollected, dzd(m['customer_payment'])),
          if (byDriver) ...[
            OrderAmount(l10n.moneyDriverKeeps, dzd(m['driver_keeps'])),
            OrderAmount(
              isStore ? l10n.moneyDriverToStore : l10n.moneyDriverToRestaurant,
              dzd(m['driver_to_restaurant']),
            ),
            OrderAmount(
              l10n.moneyHeldForPlatform,
              dzd(m['driver_holds_for_system']),
            ),
          ] else ...[
            OrderAmount(
              isStore ? l10n.moneyStoreKeeps : l10n.moneyRestaurantKeeps,
              dzd(m['restaurant_keeps']),
            ),
            OrderAmount(
              l10n.moneyHeldForPlatform,
              dzd(m['restaurant_holds_for_system']),
            ),
          ],
          const Divider(height: 20),
          ...payable(
            isStore
                ? l10n.moneyPayableToStoreBefore
                : l10n.moneyPayableToRestaurantBefore,
            isStore ? l10n.moneyPayableToStore : l10n.moneyPayableToRestaurant,
            m['system_owes_restaurant'],
            m['rounding_to_restaurant'],
          ),
          if (byDriver) ...[
            ...payable(
              l10n.moneyPayableToDriverBefore,
              l10n.moneyPayableToDriver,
              m['system_owes_driver'],
              m['rounding_to_driver'],
            ),
            OrderAmount(
              l10n.moneyOwedByDriver,
              dzd(m['driver_owes_system']),
              bold: true,
            ),
            if (m['rounding_held'] > 0)
              OrderAmount(l10n.moneyRoundingHeld, dzd(m['rounding_held'])),
          ],
          if (!byDriver || m['restaurant_owes_system'] > 0)
            OrderAmount(
              isStore ? l10n.moneyOwedByStore : l10n.moneyOwedByRestaurant,
              dzd(m['restaurant_owes_system']),
              bold: true,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              switch ((m.settledAt, m.reversedAt)) {
                (_, final reversed?) => l10n.moneyReversedAt(
                  orderTime(reversed),
                ),
                (final settled?, null) => l10n.moneySettledAt(
                  orderTime(settled),
                ),
                _ => l10n.moneyNotSettled,
              },
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
