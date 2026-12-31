import 'package:delivery_manager/features/dashboard/presentation/settings_topics.dart';
import 'package:delivery_manager/features/dashboard/presentation/widgets/settings_body.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// One topic of the platform settings: its settings, section by section, and
/// the pages it leads to.
class DashboardCategoryScreen extends StatelessWidget {
  /// The topic's id (settingsTopics).
  final String category;

  const DashboardCategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    SettingsTopic? topicOf(List<SettingsTopic> topics) =>
        topics.where((topic) => topic.id == category).firstOrNull;

    final l10n = AppLocalizations.of(context)!;
    return SettingsPageBody(
      title: topicOf(settingsTopics(l10n, const []))?.name ?? l10n.dashboard,
      builder: (context, topics) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        children: [
          for (final section in topicOf(topics)?.sections ?? <SettingsSection>[])
            SettingsSectionCard(section: section),
        ],
      ),
    );
  }
}
