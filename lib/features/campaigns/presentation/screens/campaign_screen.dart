import 'dart:convert';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_dialog.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_labels.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/results_sections.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

/// A campaign's page (the owner's ask, 2026-12-09): what its codes brought
/// together, then a line per code, 10 at a time as the page is scrolled, each
/// opening what it brought alone. A new code is made in the coupon form, the
/// campaign filled in, or several at once (2026-12-30), handed out from here:
/// copied, or shared as a file. The page is read again on the way back from a
/// code, which may have been changed there.
class CampaignScreen extends StatefulWidget {
  final int id;

  const CampaignScreen({super.key, required this.id});

  @override
  State<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends State<CampaignScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({int? codeId}) => context.read<CampaignsBloc>().add(
    LoadCampaignEvent(widget.id, codeId: codeId),
  );

  /// Asks the kind of code, then opens the coupon form in the campaign, for
  /// one code or [several] at once.
  Future<void> _newCode(Campaign campaign, {bool several = false}) async {
    final l10n = AppLocalizations.of(context)!;
    final kind = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(l10n.whichKindOfCode),
        children: [
          for (final (target, label) in [
            ('subtotal', l10n.restaurantCoupons),
            ('delivery_fee', l10n.deliveryCoupons),
            ('final_total', l10n.globalCoupons),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(target),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(label),
            ),
        ],
      ),
    );
    if (kind == null || !mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<CouponsBloc>(),
          child: AddEditCouponScreen(
            discountTarget: kind,
            campaignId: campaign.id,
            campaignName: campaign.name,
            several: several,
          ),
        ),
      ),
    );
    // Several may have been made though their answer was lost on the way
    if ((saved == true || several) && mounted) _load();
  }

  Future<void> _openCode(CampaignCode code) async {
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.couponResults, arguments: {'id': code.id});
    if (mounted) _load(codeId: code.id);
  }

  Future<void> _copy(String text, String said) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    // Codes copied one after the other: the last one is said at once
    ScaffoldMessenger.of(context).clearSnackBars();
    ErrorSnackBar.showConfirmation(context, said);
  }

  /// Shares the codes made together as a file of one column.
  // shortcut: Excel shows a typed code like DEC25 as a date; share an .xlsx
  // if typed codes are handed out this way (made-up ones never look like one)
  Future<void> _share(Campaign campaign, CodeBatch batch) async {
    // Without the characters a file's name refuses
    final name = campaign.name.replaceAll(
      RegExp(r'[\\/:*?"<>|\x00-\x1F]'),
      '-',
    );
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(['Code', ...batch.codes].join('\r\n')),
              mimeType: 'text/csv',
            ),
          ],
          fileNameOverrides: ['$name.csv'],
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ErrorSnackBar.show(context, AppLocalizations.of(context)!.fileNotShared);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<CampaignsBloc, CampaignsState>(
      listenWhen: (previous, current) =>
          current.actionFailure != null &&
          previous.actionFailure != current.actionFailure,
      listener: (context, state) {
        ErrorSnackBar.show(context, state.actionFailure);
        context.read<CampaignsBloc>().add(const ClearCampaignsFailureEvent());
      },
      builder: (context, state) {
        final details = state.details;
        return Scaffold(
          appBar: AppBar(
            title: Text(details?.campaign.name ?? l10n.campaigns),
            backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              if (details != null)
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: l10n.editCampaign,
                  onPressed: () =>
                      CampaignDialog.show(context, campaign: details.campaign),
                ),
            ],
          ),
          body: switch ((state.detailsStatus, details)) {
            (CampaignsStatus.error, _) => OrdersFailure(
              message: state.detailsError ?? '',
              onRetry: _load,
            ),
            (_, null) => const Center(
              child: CircularProgressIndicator(color: ThemeColors.brandOrange),
            ),
            (_, final details?) => LoadMoreOnScroll(
              hasMore: details.hasMoreCodes,
              // Nor while the page is read again
              isLoadingMore:
                  state.isLoadingMore ||
                  state.detailsStatus == CampaignsStatus.loading,
              itemCount: details.codes.length,
              onLoadMore: () =>
                  context.read<CampaignsBloc>().add(const LoadMoreCodesEvent()),
              child: RefreshIndicator(
                color: ThemeColors.brandOrange,
                onRefresh: () async => _load(),
                child: _page(context, details, state.isLoadingMore),
              ),
            ),
          },
        );
      },
    );
  }

  Widget _page(
    BuildContext context,
    CampaignDetails details,
    bool isLoadingMore,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final campaign = details.campaign;
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (campaign.description case final description?) ...[
          Text(description),
          const SizedBox(height: 8),
        ],
        Text(
          [
            l10n.campaignCodesCount(campaign.codesCount),
            l10n.activeCodesCount(campaign.activeCodesCount),
            if (campaign.oncePerCustomer) l10n.oncePerCustomer,
          ].join(' · '),
          style: quiet,
        ),
        if ((campaign.startsOn, campaign.endsOn) case (final from?, final to?))
          Text(campaignDays(context, from, to), style: quiet),
        const SizedBox(height: 16),
        EqualButtonRow(
          children: [
            ElevatedButton.icon(
              onPressed: () => _newCode(campaign),
              icon: const Icon(Icons.add),
              label: Text(l10n.newCode),
            ),
            TextButton(
              onPressed: () => _newCode(campaign, several: true),
              child: Text(l10n.severalCodes),
            ),
          ],
        ),
        const SizedBox(height: 12),
        EqualButtonRow(
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.orders,
                arguments: {'campaignId': campaign.id, 'label': campaign.name},
              ),
              child: Text(l10n.seeItsOrders),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final batch in details.batches)
          _BatchCard(
            batch: batch,
            onCopy: () => _copy(
              batch.codes.join('\n'),
              l10n.codesCopied(batch.codes.length),
            ),
            onShare: () => _share(campaign, batch),
          ),
        ResultsSections(results: details.results),
        const SizedBox(height: 8),
        Text(
          l10n.campaignCodes,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (details.codes.isEmpty) Text(l10n.noCodesInCampaign, style: quiet),
        for (final code in details.codes)
          _CodeLine(
            code: code,
            onTap: () => _openCode(code),
            onCopy: () => _copy(code.code, l10n.codeCopied(code.code)),
          ),
        if (isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: ThemeColors.brandOrange),
            ),
          ),
      ],
    );
  }
}

/// Codes made together: their discount, when, and the ways to hand them out.
class _BatchCard extends StatelessWidget {
  final CodeBatch batch;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  const _BatchCard({
    required this.batch,
    required this.onCopy,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final moment = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).add_Hm();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                l10n.campaignCodesCount(batch.codes.length),
                codeDiscount(l10n, batch.type, batch.value),
                codeKind(l10n, batch.discountTarget),
              ].join(' · '),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (batch.madeAt case final madeAt?)
              Text(
                l10n.codesMadeOn(moment.format(madeAt)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 12),
            EqualButtonRow(
              children: [
                TextButton(onPressed: onCopy, child: Text(l10n.copyAll)),
                TextButton(onPressed: onShare, child: Text(l10n.fileForExcel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A code of the campaign: its discount, and what it brought alone.
class _CodeLine extends StatelessWidget {
  final CampaignCode code;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const _CodeLine({
    required this.code,
    required this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      code.code,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy),
                    tooltip: l10n.copyCode,
                  ),
                ],
              ),
              Text(
                [
                  codeDiscount(l10n, code.type, code.value),
                  codeKind(l10n, code.discountTarget),
                  codeStatus(l10n, code.status),
                  if (code.issuerType == 'restaurant') l10n.restaurant,
                ].join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              StatTiles(
                tiles: [
                  ('${code.results.orders}', l10n.orders),
                  ('${code.results.newCustomers}', l10n.newCustomers),
                  ('${code.results.after.orders}', l10n.afterwards),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
