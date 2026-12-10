import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_labels.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/results_sections.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What one code brought (the owner's ask, 2026-12-09), from its campaign's
/// page or its coupon card: the same numbers as a campaign's. Changed in the
/// coupon form, it is read again.
class CouponResultsScreen extends StatefulWidget {
  final int couponId;

  const CouponResultsScreen({super.key, required this.couponId});

  @override
  State<CouponResultsScreen> createState() => _CouponResultsScreenState();
}

class _CouponResultsScreenState extends State<CouponResultsScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<CampaignsBloc>().add(
    LoadCouponResultsEvent(widget.couponId),
  );

  Future<void> _edit(CouponResults page) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<CouponsBloc>(),
          child: AddEditCouponScreen(
            coupon: page.coupon,
            discountTarget: page.coupon.discountTarget,
          ),
        ),
      ),
    );
    if (saved == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<CampaignsBloc, CampaignsState>(
      builder: (context, state) {
        final page = state.couponResults;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              page == null ? l10n.results : l10n.resultsOf(page.coupon.code),
            ),
            backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: switch ((state.detailsStatus, page)) {
            (CampaignsStatus.error, _) => OrdersFailure(
              message: state.detailsError ?? '',
              onRetry: _load,
            ),
            (_, null) => const Center(
              child: CircularProgressIndicator(color: ThemeColors.brandOrange),
            ),
            (_, final page?) => RefreshIndicator(
              color: ThemeColors.brandOrange,
              onRefresh: () async => _load(),
              child: _page(context, page),
            ),
          },
        );
      },
    );
  }

  Widget _page(BuildContext context, CouponResults page) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final coupon = page.coupon;
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          [
            codeDiscount(l10n, coupon.type, coupon.value),
            codeKind(l10n, coupon.discountTarget),
            codeStatus(l10n, coupon.status),
            if (coupon.issuerType == 'restaurant') l10n.restaurant,
          ].join(' · '),
          style: theme.textTheme.titleMedium,
        ),
        Text(
          campaignDays(context, coupon.startDate, coupon.endDate),
          style: quiet,
        ),
        if (coupon.campaignName case final campaign?) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.campaign_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(campaign, style: quiet)),
            ],
          ),
        ],
        const SizedBox(height: 16),
        EqualButtonRow(
          children: [
            ElevatedButton.icon(
              onPressed: () => _edit(page),
              icon: const Icon(Icons.edit),
              label: Text(l10n.edit),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.orders,
                arguments: {'couponId': coupon.id, 'label': coupon.code},
              ),
              child: Text(l10n.seeItsOrders),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResultsSections(results: page.results),
      ],
    );
  }
}
