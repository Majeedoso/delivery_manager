import 'dart:async';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_dialog.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/campaign_labels.dart';
import 'package:delivery_manager/features/campaigns/presentation/widgets/results_sections.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The campaign a code joins, as the picker gives it back.
typedef PickedCampaign = ({int id, String name});

/// The advertising campaigns (the owner's ask, 2026-12-09), the newest first,
/// 10 at a time as the list is scrolled, found by their name: each with its
/// codes, their days and what they brought. A campaign is read again on the
/// way back from its page, where codes come and go; a new one opens it at once.
///
/// [picking]: the coupon form's picker; a tap closes the page with that
/// campaign (a PickedCampaign) instead of opening it.
class CampaignsScreen extends StatefulWidget {
  final bool picking;

  const CampaignsScreen({super.key, this.picking = false});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  final _search = TextEditingController();
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _load() => context.read<CampaignsBloc>().add(
    LoadCampaignsEvent(_search.text.trim()),
  );

  /// Asks once the manager stops typing.
  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final words = _search.text.trim();
      if (words != context.read<CampaignsBloc>().state.query.search) _load();
    });
  }

  Future<void> _open(Campaign campaign) async {
    if (widget.picking) {
      final PickedCampaign picked = (id: campaign.id, name: campaign.name);
      return Navigator.of(context).pop(picked);
    }
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.campaign, arguments: {'id': campaign.id});
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.picking ? l10n.chooseCampaign : l10n.campaigns),
        backgroundColor: isDark ? Colors.black : CampaignsScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: Semantics(
        identifier: 'campaigns.new',
        container: true,
        child: FloatingActionButton(
          onPressed: () => CampaignDialog.show(context),
          backgroundColor: CampaignsScreen._orange,
          tooltip: l10n.newCampaign,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      body: BlocConsumer<CampaignsBloc, CampaignsState>(
        listenWhen: (previous, current) =>
            previous.created != current.created ||
            current.actionFailure != null &&
                previous.actionFailure != current.actionFailure,
        listener: (context, state) {
          if (state.actionFailure case final failure?) {
            ErrorSnackBar.show(context, failure);
            context.read<CampaignsBloc>().add(
              const ClearCampaignsFailureEvent(),
            );
          } else if (!widget.picking) {
            _open(state.created!);
          }
        },
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                controller: _search,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: l10n.searchCampaigns,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, CampaignsState state) {
    final l10n = AppLocalizations.of(context)!;

    if (state.status == CampaignsStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: CampaignsScreen._orange),
      );
    }
    if (state.status == CampaignsStatus.error) {
      return OrdersFailure(message: state.errorMessage ?? '', onRetry: _load);
    }
    if (state.campaigns.isEmpty) {
      final searched = state.query.search.isNotEmpty;
      return RefreshIndicator(
        color: CampaignsScreen._orange,
        onRefresh: () async => _load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Icon(
              Icons.campaign_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              searched ? l10n.noCampaignsFound : l10n.noCampaignsYet,
              textAlign: TextAlign.center,
            ),
            if (!searched) ...[
              const SizedBox(height: 8),
              Text(
                l10n.noCampaignsYetHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: state.campaigns.length,
      onLoadMore: () =>
          context.read<CampaignsBloc>().add(const LoadMoreCampaignsEvent()),
      child: RefreshIndicator(
        color: CampaignsScreen._orange,
        onRefresh: () async => _load(),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: state.campaigns.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.campaigns.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: CampaignsScreen._orange,
                  ),
                ),
              );
            }
            final campaign = state.campaigns[index];
            return _CampaignCard(
              campaign: campaign,
              onTap: () => _open(campaign),
            );
          },
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final Campaign campaign;
  final VoidCallback onTap;

  const _CampaignCard({required this.campaign, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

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
              Text(
                campaign.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (campaign.description case final description?) ...[
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: quiet,
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '${l10n.campaignCodesCount(campaign.codesCount)} · '
                '${l10n.activeCodesCount(campaign.activeCodesCount)}',
                style: quiet,
              ),
              if ((campaign.startsOn, campaign.endsOn)
                  case (final from?, final to?))
                Text(campaignDays(context, from, to), style: quiet),
              const SizedBox(height: 12),
              StatTiles(
                tiles: [
                  ('${campaign.orders}', l10n.orders),
                  ('${campaign.customers}', l10n.customersLabel),
                  (orderMoney(l10n, campaign.discount), l10n.discount),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
