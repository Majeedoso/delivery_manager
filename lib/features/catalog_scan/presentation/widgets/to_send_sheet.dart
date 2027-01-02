import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Why the phone and the server stopped talking: the server's words when it
/// had some. Null when they went to the end.
String? syncProblemText(AppLocalizations l10n, CatalogSyncState state) =>
    switch (state.problem) {
      null => null,
      SyncProblem.offline => l10n.noInternetConnection,
      SyncProblem.signedOut => l10n.signInToSend(state.outbox.waiting),
      SyncProblem.notKept => l10n.notKeptOnPhone,
      SyncProblem.notNow || SyncProblem.refused =>
        state.message.isEmpty ? l10n.serverNotNow : state.message,
    };

/// The checks the server does not have yet, and how old the phone's catalog
/// is. One the server refused stays here until it is taken or given up.
class ToSendSheet extends StatelessWidget {
  const ToSendSheet({super.key});

  Future<void> _forget(BuildContext context, RefusedCheck check) async {
    final sync = context.read<CatalogSyncBloc>();
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          content: Text(l10n.deleteCheckQuestion),
          actions: [
            EqualButtonRow(
              children: [
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.delete),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
              ],
            ),
          ],
        );
      },
    );
    if (isSure == true) sync.add(ForgetCheckEvent(check.uuid));
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CatalogSyncBloc, CatalogSyncState>(builder: _sheet);

  Widget _sheet(BuildContext context, CatalogSyncState state) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sync = context.read<CatalogSyncBloc>();
    final Outbox(:waiting, :refused, :inReview) = state.outbox;
    final error = TextStyle(color: theme.colorScheme.error);
    const gap = SizedBox(height: 12);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.toSend, style: theme.textTheme.titleLarge),
            gap,
            if (waiting > 0 || refused.isEmpty) Text(l10n.checksToSend(waiting)),
            if (inReview > 0) Text(l10n.checksInReview(inReview)),
            if (state.lastSync case final lastSync?)
              Text(
                l10n.catalogUpdatedOn(
                  DateFormat.yMMMd(l10n.localeName).add_Hm().format(lastSync),
                ),
              ),
            if (syncProblemText(l10n, state) case final problem?) ...[
              gap,
              Text(problem, style: error),
            ],
            if (refused.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.refusedByServer, style: theme.textTheme.titleSmall),
              for (final check in refused)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    check.label.isEmpty ? check.barcode ?? '' : check.label,
                  ),
                  subtitle: Text(check.reason, style: error),
                  trailing: IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _forget(context, check),
                  ),
                ),
              OutlinedButton(
                onPressed: state.isBusy
                    ? null
                    : () => sync.add(const RetryRefusedEvent()),
                child: Text(l10n.tryAgain),
              ),
            ],
            if (state.isBusy) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              if (state.downloaded > 0) ...[
                const SizedBox(height: 8),
                Text(l10n.productsReceived(state.downloaded)),
              ],
            ],
            const SizedBox(height: 16),
            if (state.problem == SyncProblem.signedOut)
              FilledButton(
                onPressed: () => Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false),
                child: Text(l10n.login),
              )
            else
              FilledButton(
                onPressed: state.isBusy
                    ? null
                    : () => sync.add(const SyncCatalogEvent(isAsked: true)),
                child: Text(l10n.sendNow),
              ),
          ],
        ),
      ),
    );
  }
}
