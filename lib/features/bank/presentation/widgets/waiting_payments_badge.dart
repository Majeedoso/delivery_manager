import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/widgets/read_again.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_transactions_usecase.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// [child] (a door to the bank) with the number of payments that wait for a
/// manager's answer: nothing told of them (the owner's choice, 2026-12-31).
/// Read again on a payment's message and on every return; not read, the last
/// number stays.
class WaitingPaymentsBadge extends StatefulWidget {
  const WaitingPaymentsBadge({super.key, required this.child});

  final Widget child;

  @override
  State<WaitingPaymentsBadge> createState() => _WaitingPaymentsBadgeState();
}

class _WaitingPaymentsBadgeState extends State<WaitingPaymentsBadge>
    with ReadAgain<WaitingPaymentsBadge> {
  int _waiting = 0;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void whenBack() => _read();

  @override
  void whenAnnounced() => _read();

  Future<void> _read() async {
    final page = await sl<GetTransactionsUseCase>()(
      GetTransactionsParams(status: 'pending', perPage: 1),
    );
    if (!mounted) return;
    page.fold((_) {}, (page) => setState(() => _waiting = page.total));
  }

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: _waiting > 0,
    label: Text(
      _waiting > 99 ? '99+' : '$_waiting',
      semanticsLabel: AppLocalizations.of(context)!.paymentsWaiting(_waiting),
    ),
    child: widget.child,
  );
}
