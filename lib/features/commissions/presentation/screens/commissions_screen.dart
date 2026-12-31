import 'dart:async';

import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/utils/store_name.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Each restaurant's commission on its dishes, or each driver's on the
/// delivery fee (the owner's ask, 2026-12-06): the global rate (Settings →
/// Financials), or one agreed with them, 0 for none. A change applies to the
/// orders placed (a restaurant) or taken (a driver) after it. Or the most each
/// driver carries in one order, the general limit or their own.
class CommissionsScreen extends StatefulWidget {
  final CommissionParty party;

  const CommissionsScreen({super.key, required this.party});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<CommissionsScreen> createState() => _CommissionsScreenState();
}

class _CommissionsScreenState extends State<CommissionsScreen> {
  final _search = TextEditingController();
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Asks once the manager stops typing, not at every letter.
  void _searchFor(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<CommissionsBloc>().add(
        LoadCommissionsEvent(party: widget.party, search: text.trim()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(switch (widget.party) {
            CommissionParty.restaurants => l10n.restaurantCommissions,
            CommissionParty.drivers => l10n.driverCommissions,
            CommissionParty.driverWeights => l10n.driverWeightLimits,
          }),
        ),
        backgroundColor: isDark ? Colors.black : CommissionsScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<CommissionsBloc, CommissionsState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
            previous.actionFailure != current.actionFailure,
        listener: (context, state) {
          ErrorSnackBar.show(context, state.actionFailure);
          context.read<CommissionsBloc>().add(
            const ClearCommissionFailureEvent(),
          );
        },
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              // For the E2E flows: its hint is no label they can find
              child: Semantics(
                identifier: 'commissions.search',
                container: true,
                child: TextField(
                  controller: _search,
                  onChanged: _searchFor,
                  decoration: InputDecoration(
                    hintText: switch (widget.party) {
                      CommissionParty.restaurants =>
                        l10n.searchRestaurantsByName,
                      CommissionParty.drivers ||
                      CommissionParty.driverWeights => l10n.searchDriversByName,
                    },
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, CommissionsState state) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<CommissionsBloc>();

    if (state.status == CommissionsStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: CommissionsScreen._orange),
      );
    }
    if (state.status == CommissionsStatus.error) {
      return _Failure(party: widget.party, message: state.errorMessage ?? '');
    }
    if (state.items.isEmpty) {
      return Center(
        child: Text(switch (widget.party) {
          CommissionParty.restaurants => l10n.noRestaurantsFound,
          CommissionParty.drivers ||
          CommissionParty.driverWeights => l10n.noDriversFound,
        }),
      );
    }

    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: state.items.length,
      onLoadMore: () => bloc.add(
        LoadCommissionsEvent(party: widget.party, page: state.currentPage + 1),
      ),
      child: RefreshIndicator(
        color: CommissionsScreen._orange,
        onRefresh: () async =>
            bloc.add(LoadCommissionsEvent(party: widget.party)),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: state.items.length + (state.isLoadingMore ? 2 : 1),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(switch (widget.party) {
                  CommissionParty.restaurants => l10n.restaurantCommissionsHelp,
                  CommissionParty.drivers => l10n.driverCommissionsHelp,
                  CommissionParty.driverWeights => l10n.driverWeightLimitsHelp,
                }, style: Theme.of(context).textTheme.bodyMedium),
              );
            }
            if (index > state.items.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: CommissionsScreen._orange,
                  ),
                ),
              );
            }
            final item = state.items[index - 1];
            return _CommissionTile(
              party: widget.party,
              item: item,
              busy: state.busyId == item.id,
              onTap: () => _edit(context, item, state.globalPercentage),
            );
          },
        ),
      ),
    );
  }

  void _edit(BuildContext context, Commission item, double? globalPercentage) {
    final bloc = context.read<CommissionsBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => _CommissionDialog(
        party: widget.party,
        item: item,
        globalPercentage: globalPercentage ?? item.percentage,
        onSave: (percentage) => bloc.add(
          SetCommissionEvent(
            party: widget.party,
            id: item.id,
            percentage: percentage,
          ),
        ),
      ),
    );
  }
}

class _CommissionTile extends StatelessWidget {
  final CommissionParty party;
  final Commission item;
  final bool busy;
  final VoidCallback onTap;

  const _CommissionTile({
    required this.party,
    required this.item,
    required this.busy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final own = item.ownPercentage;
    final rate = percentText(own ?? item.percentage);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantLabel(l10n, item.name, item.isStore),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: own == null
                            ? scheme.secondaryContainer
                            : scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        switch (party) {
                          CommissionParty.driverWeights =>
                            own == null
                                ? l10n.weightLimitGeneral(rate)
                                : l10n.weightLimitOwn(rate),
                          _ =>
                            own == null
                                ? l10n.commissionGlobalRate(rate)
                                : l10n.commissionOwnRate(rate),
                        },
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: own == null
                              ? scheme.onSecondaryContainer
                              : scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: CommissionsScreen._orange,
                      ),
                    )
                  : Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rate: the global one, or their own from 0 to 100; a driver's weight limit,
/// from 1 to 1000 kg.
class _CommissionDialog extends StatefulWidget {
  final CommissionParty party;
  final Commission item;
  final double globalPercentage;

  /// The rate chosen; null for the global one.
  final ValueChanged<double?> onSave;

  const _CommissionDialog({
    required this.party,
    required this.item,
    required this.globalPercentage,
    required this.onSave,
  });

  @override
  State<_CommissionDialog> createState() => _CommissionDialogState();
}

class _CommissionDialogState extends State<_CommissionDialog> {
  late bool _global = widget.item.ownPercentage == null;
  late final _rate = TextEditingController(
    text: widget.item.ownPercentage == null
        ? ''
        : percentText(widget.item.ownPercentage!),
  );
  bool _invalid = false;

  bool get _isWeight => widget.party == CommissionParty.driverWeights;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    if (_global) {
      Navigator.of(context).pop();
      widget.onSave(null);
      return;
    }
    final rate = parseTypedAmount(_rate.text);
    if (rate == null ||
        (_isWeight
            ? rate < 1 || rate > 1000 || rate % 1 != 0
            : rate < 0 || rate > 100)) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop();
    widget.onSave(rate);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final global = percentText(widget.globalPercentage);
    return AlertDialog(
      title: Text(
        restaurantLabel(l10n, widget.item.name, widget.item.isStore),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            identifier: 'commissions.use_global',
            container: true,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _isWeight
                    ? l10n.useGeneralWeightLimit(global)
                    : l10n.useGlobalCommission(global),
              ),
              value: _global,
              onChanged: (on) => setState(() {
                _global = on;
                _invalid = false;
              }),
            ),
          ),
          if (!_global) ...[
            const SizedBox(height: 8),
            Semantics(
              identifier: 'commissions.rate',
              container: true,
              child: TextField(
                controller: _rate,
                autofocus: true,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: !_isWeight,
                ),
                onChanged: (_) {
                  if (_invalid) setState(() => _invalid = false);
                },
                decoration: InputDecoration(
                  labelText: _isWeight
                      ? l10n.weightLimitLabel
                      : l10n.commissionPercentLabel,
                  errorText: !_invalid
                      ? null
                      : _isWeight
                      ? l10n.weightLimitInvalid
                      : l10n.commissionPercentInvalid,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ],
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(onPressed: _save, child: Text(l10n.save)),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  final CommissionParty party;
  final String message;

  const _Failure({required this.party, required this.message});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade400, size: 48),
            const SizedBox(height: 12),
            Text(
              message.isEmpty
                  ? l10n.errorOccurred
                  : ErrorMessageMapper.getUserFriendlyMessage(message, l10n),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.read<CommissionsBloc>().add(
                LoadCommissionsEvent(party: party),
              ),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
