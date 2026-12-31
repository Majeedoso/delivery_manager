import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/bank/presentation/widgets/waiting_payments_badge.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

class BankMainScreen extends StatelessWidget {
  static const String route = '/bank';

  const BankMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.bank)),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: MaterialTheme.getGradientBackground(context),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.all(2.5.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: MaterialTheme.getSpacing('spacingGrid').w,
                      runSpacing: MaterialTheme.getSpacing('spacingGrid').w * 3,
                      children: [
                        _buildIconContainer(
                          context,
                          title: AppLocalizations.of(
                            context,
                          )!.receivablesAndPayables,
                          iconPath: 'assets/images/bank_credits_and_debts.png',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.bankReceivables),
                        ),
                        _buildIconContainer(
                          context,
                          title: AppLocalizations.of(context)!.newTransaction,
                          iconPath: 'assets/images/bank_new_transaction.png',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.bankNewTransaction),
                        ),
                        _buildIconContainer(
                          context,
                          title: AppLocalizations.of(
                            context,
                          )!.transactionsHistory,
                          iconPath:
                              'assets/images/bank_transactions_history.png',
                          countsPayments: true,
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.bankArchive),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconContainer(
    BuildContext context, {
    required String title,
    required String iconPath,
    bool countsPayments = false,
    required VoidCallback onTap,
  }) {
    final iconSize = MaterialTheme.getSpacing('containerWidthMedium').w * 1.05;
    final icon = Image.asset(
      iconPath,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.error_outline,
        size: iconSize,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );

    return SizedBox(
      width: MaterialTheme.getSpacing('containerWidthLarge').w,
      height: MaterialTheme.getSpacing('containerWidthLarge').w,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: MaterialTheme.getBorderRadiusButton(),
        ),
        child: InkWell(
          borderRadius: MaterialTheme.getBorderRadiusButton(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.2.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: iconSize,
                  child: Center(
                    child: countsPayments
                        ? WaitingPaymentsBadge(child: icon)
                        : icon,
                  ),
                ),
                SizedBox(height: 0.1.h),
                Flexible(
                  child: SizedBox(
                    height:
                        Theme.of(context).textTheme.titleMedium?.fontSize !=
                            null
                        ? Theme.of(context).textTheme.titleMedium!.fontSize! *
                              2.8
                        : 48,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 1.w),
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
