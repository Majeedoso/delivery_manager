import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/store_name.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// What a campaign's codes brought, or one code's (the owner's ask,
/// 2026-12-09): its orders and customers, the money, what the same customers
/// ordered afterwards, the platform's balance, the days and the restaurants.
/// Every number is the server's; the shares are worked out here.
class ResultsSections extends StatelessWidget {
  final CampaignResults results;

  const ResultsSections({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final r = results;
    String money(num amount) => orderMoney(l10n, amount);
    String part(int count, int of) =>
        of == 0 ? '$count' : '$count (${(count * 100 / of).round()}%)';

    if (r.orders == 0) {
      return _Section(children: [Text(l10n.notUsedYet)]);
    }
    final balanceColour = ThemeColors.readable(
      context,
      r.platformBalance < 0 ? Colors.red : Colors.green,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          title: l10n.orders,
          children: [
            _Line(l10n.resultsPlaced, '${r.orders}'),
            _Line(l10n.ordersCompleted, part(r.delivered, r.orders)),
            _Line(l10n.orderGroupCurrent, '${r.inProgress}'),
            _Line(l10n.resultsFailed, '${r.failed}'),
            _Line(l10n.customersLabel, '${r.customers}'),
            _Line(l10n.newCustomers, part(r.newCustomers, r.customers)),
          ],
        ),
        _Section(
          title: l10n.statisticsMoney,
          children: [
            _Line(l10n.resultsSales, money(r.sales)),
            if (r.averageOrder case final average?)
              _Line(l10n.averageOrderValue, money(average)),
            _Line(l10n.discountPaidByPlatform, money(r.discountPlatform)),
            if (r.discountRestaurants > 0)
              _Line(
                l10n.discountPaidByRestaurants,
                money(r.discountRestaurants),
              ),
            _Line(l10n.platformShare, money(r.platformEarned)),
          ],
        ),
        _Section(
          title: l10n.afterwards,
          info: l10n.afterwardsInfo,
          children: [
            _Line(l10n.cameBack, part(r.after.customers, r.customers)),
            _Line(l10n.orders, '${r.after.orders}'),
            _Line(l10n.sales, money(r.after.sales)),
            _Line(l10n.platformShare, money(r.after.platformEarned)),
          ],
        ),
        _Section(
          title: l10n.platformBalance,
          info: l10n.platformBalanceInfo,
          children: [
            Text(
              money(r.platformBalance),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: balanceColour,
              ),
            ),
            if (r.costPerNewCustomer case final cost?)
              _Line(l10n.costPerNewCustomer, money(cost)),
          ],
        ),
        if (r.byDay.isNotEmpty)
          _Section(title: l10n.byDay, children: [_Days(days: r.byDay)]),
        if (r.restaurants.isNotEmpty)
          _Section(
            title: l10n.restaurantsTab,
            children: [
              for (final restaurant in r.restaurants)
                _Line(
                  restaurantLabel(l10n, restaurant.name, restaurant.isStore),
                  '${restaurant.orders}',
                ),
            ],
          ),
      ],
    );
  }
}

/// A few numbers side by side, each over its name: on a campaign's card and
/// a code's line.
class StatTiles extends StatelessWidget {
  final List<(String value, String label)> tiles;

  const StatTiles({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final (value, label) in tiles)
          Expanded(
            child: Column(
              children: [
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // On one line, smaller when it must: a word wider than its
                // third ("Commandes") was broken in two
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String? title;
  final String? info;
  final List<Widget> children;

  const _Section({this.title, this.info, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
              const SizedBox(height: 8),
            ],
            ...children,
            if (info case final info?) ...[
              const SizedBox(height: 8),
              Text(
                info,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A name and its number on one line; a long name takes more lines.
class _Line extends StatelessWidget {
  final String label;
  final String value;

  const _Line(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}

/// The orders of each local day, a bar as long as its share of the busiest.
class _Days extends StatelessWidget {
  final List<DayCount> days;

  const _Days({required this.days});

  @override
  Widget build(BuildContext context) {
    final format = DateFormat.MMMd(Localizations.localeOf(context).toString());
    final busiest = days.map((day) => day.orders).reduce((a, b) => a > b ? a : b);
    // The dates as wide as the widest, on one line ("10 déc." took two in a
    // fixed column), the bars starting together
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final day in days)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: 3,
                  bottom: 3,
                  end: 8,
                ),
                child: Text(format.format(day.day)),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: busiest == 0 ? 0 : day.orders / busiest,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: ThemeColors.brandOrange,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  '${day.orders}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
