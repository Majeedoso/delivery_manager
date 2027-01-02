import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/widgets/count_badge.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_transactions_usecase.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// [child] (a door to the bank) with the number of payments that wait for a
/// manager's answer: nothing told of them (the owner's choice, 2026-12-31).
class WaitingPaymentsBadge extends StatelessWidget {
  const WaitingPaymentsBadge({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CountBadge(
    count: () async => (await sl<GetTransactionsUseCase>()(
      GetTransactionsParams(status: 'pending', perPage: 1),
    )).fold((_) => null, (page) => page.total),
    says: AppLocalizations.of(context)!.paymentsWaiting,
    child: child,
  );
}
