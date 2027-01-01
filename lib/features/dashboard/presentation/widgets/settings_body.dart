import 'package:delivery_manager/core/services/public_settings_service.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:delivery_manager/features/dashboard/presentation/settings_topics.dart';
import 'package:delivery_manager/features/dashboard/presentation/widgets/setting_row.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A page of the platform settings, read as it opens: [builder] draws the
/// topics once they are here, and what came of a change is said under it.
class SettingsPageBody extends StatefulWidget {
  final String title;
  final Widget Function(BuildContext context, List<SettingsTopic> topics)
  builder;

  const SettingsPageBody({
    super.key,
    required this.title,
    required this.builder,
  });

  @override
  State<SettingsPageBody> createState() => _SettingsPageBodyState();
}

class _SettingsPageBodyState extends State<SettingsPageBody> {
  DashboardBloc get _bloc => context.read<DashboardBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(const LoadSettingsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.title)),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: MaterialTheme.getGradientBackground(context),
        child: BlocConsumer<DashboardBloc, DashboardState>(
          listenWhen: (previous, current) =>
              previous.updateStatus != current.updateStatus,
          listener: (context, state) {
            if (state.updateStatus == DashboardUpdateStatus.success) {
              ErrorSnackBar.showConfirmation(
                context,
                l10n.settingUpdatedSuccessfully,
              );
              // This app follows some of them too: whether a dish needs its
              // weight, the maps
              sl<PublicSettingsService>().refresh();
            } else if (state.updateStatus == DashboardUpdateStatus.error &&
                state.updateErrorMessage != null) {
              ErrorSnackBar.show(context, state.updateErrorMessage!);
            }
          },
          builder: (context, state) {
            // Read again, the settings stay on the page meanwhile
            if (state.settings.isEmpty) {
              return switch (state.settingsStatus) {
                DashboardSettingsStatus.error => OrdersFailure(
                  message: state.errorMessage ?? l10n.failedToLoadSettings,
                  onRetry: () =>
                      _bloc.add(const LoadSettingsEvent(refresh: true)),
                ),
                DashboardSettingsStatus.loaded => Center(
                  child: Text(l10n.noSettingsFound),
                ),
                _ => const Center(
                  child: CircularProgressIndicator(
                    color: ThemeColors.brandOrange,
                  ),
                ),
              };
            }
            return RefreshIndicator(
              color: ThemeColors.brandOrange,
              onRefresh: () async =>
                  _bloc.add(const LoadSettingsEvent(refresh: true)),
              child: widget.builder(
                context,
                settingsTopics(l10n, state.settings),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A section's settings, and the pages it leads to, in one card under its
/// title.
class SettingsSectionCard extends StatelessWidget {
  final SettingsSection section;

  /// Named before the section when it is out of its page: in the search.
  final String? topic;

  const SettingsSectionCard({super.key, required this.section, this.topic});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<DashboardBloc>().state;
    final savingId = state.updateStatus == DashboardUpdateStatus.loading
        ? state.updatingSettingId
        : null;
    final rows = <Widget>[
      for (final setting in section.settings)
        SettingRow(setting: setting, saving: setting.id == savingId),
      for (final page in section.pages)
        Semantics(
          container: true,
          child: ListTile(
            leading: Icon(page.icon, color: ThemeColors.brandOrange),
            title: Text(
              page.title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              page.hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.of(context).pushNamed(page.route);
            },
          ),
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              topic == null ? section.title : '$topic · ${section.title}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
