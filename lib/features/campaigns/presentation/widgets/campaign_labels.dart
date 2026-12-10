import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// A code's discount: "10%", "200 DZD".
String codeDiscount(AppLocalizations l10n, String type, int value) =>
    type == 'percentage' ? '$value%' : orderMoney(l10n, value);

/// What a code takes its discount off, as the coupon form says it.
String codeKind(AppLocalizations l10n, String discountTarget) =>
    switch (discountTarget) {
      'delivery_fee' => l10n.deliveryFee,
      'final_total' => l10n.finalTotalGlobal,
      _ => l10n.orderSubtotal,
    };

/// A code's status in the manager's language.
String codeStatus(AppLocalizations l10n, String status) => switch (status) {
  'active' => l10n.active,
  'draft' => l10n.draft,
  'disabled' => l10n.disabled,
  _ => status,
};

/// Days as the coupon cards write them: "1 mars 2026 – 30 mars 2026".
String campaignDays(BuildContext context, DateTime from, DateTime to) {
  final day = DateFormat.yMMMd(Localizations.localeOf(context).toString());
  return '${day.format(from)} – ${day.format(to)}';
}
