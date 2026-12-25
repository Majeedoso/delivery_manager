import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_bloc.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The other apps' status (the owner's ask, 2026-12-25): each one Online,
/// Offline (a message alone, while changes are made) or Preview (everything
/// read, nothing sent), all five at once or each on its own, and the note the
/// Offline screen shows. One Save sends it all; it asks first when an app
/// leaves Online while orders are in progress, which then stop moving.
class AppsStatusScreen extends StatefulWidget {
  const AppsStatusScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<AppsStatusScreen> createState() => _AppsStatusScreenState();
}

class _AppsStatusScreenState extends State<AppsStatusScreen> {
  /// The apps as the manager chose them; null until a change, and again once
  /// they are saved.
  Map<ManagedApp, AppStatus>? _apps;

  final _note = TextEditingController();

  /// The note the server keeps, put in the field once read.
  String? _noteRead;

  AppsStatusBloc get _bloc => context.read<AppsStatusBloc>();

  @override
  void initState() {
    super.initState();
    _readNote(_bloc.state);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Map<ManagedApp, AppStatus> _chosen(AppsStatus server) =>
      _apps ?? {for (final app in ManagedApp.values) app: server.of(app)};

  String? get _noteTyped => _note.text.trim().isEmpty ? null : _note.text.trim();

  bool _unsaved(AppsStatusState state) {
    final server = state.appsStatus;
    if (server == null) return false;
    return !mapEquals(_chosen(server), server.apps) ||
        _noteTyped != server.note;
  }

  void _choose(AppsStatus server, Iterable<ManagedApp> apps, AppStatus status) =>
      setState(() => _apps = {..._chosen(server), for (final app in apps) app: status});

  Future<void> _save() async {
    final server = _bloc.state.appsStatus;
    if (server == null) return;
    final chosen = _chosen(server);
    final leaving = ManagedApp.values.any(
      (app) =>
          server.of(app) == AppStatus.online && chosen[app] != AppStatus.online,
    );
    if (leaving && server.ordersInProgress > 0 && !await _confirm(server)) {
      return;
    }
    _bloc.add(SaveAppsStatusEvent(apps: chosen, note: _noteTyped));
  }

  /// Orders in progress would stop moving: asked first.
  Future<bool> _confirm(AppsStatus server) async {
    final l10n = AppLocalizations.of(context)!;
    final answer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.appsStatusConfirmTitle),
        content: Text(l10n.ordersInProgressWarning(server.ordersInProgress)),
        actions: [
          EqualButtonRow(
            children: [
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppsStatusScreen._orange,
                  foregroundColor: Colors.white,
                ),
                child: Text(l10n.save),
              ),
              OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ],
      ),
    );
    return answer == true;
  }

  /// Whether the page may be left: changes not saved are asked about (Save
  /// sends them, and stays).
  Future<bool> _mayLeave() async {
    if (!_unsaved(_bloc.state)) return true;
    return await UnsavedChangesDialog.show(context, onSave: _save) == true;
  }

  /// Puts the server's note in the field, once: on a page opened already read
  /// too, which no state change tells.
  void _readNote(AppsStatusState state) {
    final server = state.appsStatus;
    if (server != null && _noteRead == null) {
      _noteRead = server.note ?? '';
      _note.text = _noteRead!;
    }
  }

  void _listen(BuildContext context, AppsStatusState state) {
    final server = state.appsStatus;
    _readNote(state);
    final failure = state.saveFailure;
    if (failure != null) {
      ErrorSnackBar.show(context, failure);
      _bloc.add(const ClearAppsStatusOutcomeEvent());
    } else if (state.saved) {
      setState(() => _apps = null);
      _note.text = server?.note ?? '';
      ErrorSnackBar.showConfirmation(
        context,
        AppLocalizations.of(context)!.appsStatusSaved,
      );
      _bloc.add(const ClearAppsStatusOutcomeEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<AppsStatusBloc, AppsStatusState>(
      listener: _listen,
      builder: (context, state) {
        final unsaved = _unsaved(state);
        return PopScope(
          canPop: !unsaved,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || !await _mayLeave() || !context.mounted) return;
            Navigator.of(context).pop();
          },
          child: Scaffold(
            appBar: AppBar(
              title: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.appsStatus),
              ),
              backgroundColor: isDark ? Colors.black : AppsStatusScreen._orange,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: _body(context, state),
            bottomNavigationBar: state.appsStatus != null
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: ElevatedButton(
                        onPressed: unsaved && !state.saving ? _save : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppsStatusScreen._orange,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(l10n.save),
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, AppsStatusState state) {
    final server = state.appsStatus;
    if (state.status == AppsStatusLoad.error && server == null) {
      return OrdersFailure(
        message: state.errorMessage ?? '',
        onRetry: () => _bloc.add(const LoadAppsStatusEvent()),
      );
    }
    if (server == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppsStatusScreen._orange),
      );
    }

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final chosen = _chosen(server);
    final statuses = chosen.values.toSet();
    return IgnorePointer(
      // While a save is sent, a change would be lost
      ignoring: state.saving,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.appsStatusHelp,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          if (server.ordersInProgress > 0) ...[
            const SizedBox(height: 12),
            _Warning(text: l10n.ordersInProgressWarning(server.ordersInProgress)),
          ],
          const SizedBox(height: 16),
          _AppRow(
            key: const ValueKey('appsStatus.all'),
            title: l10n.allApps,
            bold: true,
            status: statuses.length == 1 ? statuses.single : null,
            onChanged: (status) => _choose(server, ManagedApp.values, status),
          ),
          const Divider(height: 32),
          for (final app in ManagedApp.values)
            _AppRow(
              key: ValueKey('appsStatus.${app.name}'),
              title: _appName(l10n, app),
              status: chosen[app],
              onChanged: (status) => _choose(server, [app], status),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            maxLength: 500,
            maxLines: 3,
            minLines: 1,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.offlineNote,
              helperText: l10n.offlineNoteHelp,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  static String _appName(AppLocalizations l10n, ManagedApp app) =>
      switch (app) {
        ManagedApp.customer => l10n.customer,
        ManagedApp.restaurant => l10n.restaurant,
        ManagedApp.store => l10n.store,
        ManagedApp.driver => l10n.driver,
        ManagedApp.operator => l10n.operator,
      };
}

/// An app's name above its three statuses; none chosen while [status] is
/// null (the five apps differ, on the All apps row).
class _AppRow extends StatelessWidget {
  final String title;
  final bool bold;
  final AppStatus? status;
  final ValueChanged<AppStatus> onChanged;

  const _AppRow({
    super.key,
    required this.title,
    required this.status,
    required this.onChanged,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<AppStatus>(
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            selected: {?status},
            onSelectionChanged: (selected) {
              if (selected.isNotEmpty) onChanged(selected.single);
            },
            segments: [
              for (final option in AppStatus.values)
                ButtonSegment(
                  value: option,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(switch (option) {
                      AppStatus.online => l10n.appStatusOnline,
                      AppStatus.offline => l10n.appStatusOffline,
                      AppStatus.preview => l10n.appStatusPreview,
                    }),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The orders in progress, which stop moving while an app is not Online.
class _Warning extends StatelessWidget {
  final String text;

  const _Warning({required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppsStatusScreen._orange.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded, color: AppsStatusScreen._orange),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
