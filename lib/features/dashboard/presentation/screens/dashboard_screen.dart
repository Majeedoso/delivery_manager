import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/search_text.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/setting_texts.dart';
import 'package:delivery_manager/features/dashboard/presentation/settings_topics.dart';
import 'package:delivery_manager/features/dashboard/presentation/widgets/settings_body.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The platform's settings: their topics, each opening its page, and a search
/// that finds any of them and changes it on the spot (the owner's ask,
/// 2026-12-24).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(SettingsTopic topic) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.dashboardCategory,
      arguments: {'category': topic.id},
    );
    // What was changed there, for the search
    if (mounted) context.read<DashboardBloc>().add(const LoadSettingsEvent());
  }

  /// The settings and the pages that hold every word of [typed], the names of
  /// their topic and section counted, under their sections.
  List<Widget> _found(List<SettingsTopic> topics, String typed) {
    final l10n = AppLocalizations.of(context)!;
    final words = typed.split(' ');

    SettingsSection matching(SettingsTopic topic, SettingsSection section) {
      bool holds(String name, String line) {
        final text = searchText('${topic.name} ${section.title} $name $line');
        return words.every(text.contains);
      }

      return (
        title: section.title,
        settings: [
          for (final setting in section.settings)
            if (holds(
              settingName(l10n, setting.key),
              settingTexts(l10n, setting.key)?.role ?? '',
            ))
              setting,
        ],
        pages: [
          for (final page in section.pages)
            if (holds(page.title, page.hint)) page,
        ],
      );
    }

    return [
      for (final topic in topics)
        for (final section in topic.sections.map((s) => matching(topic, s)))
          if (section.settings.isNotEmpty || section.pages.isNotEmpty)
            SettingsSectionCard(topic: topic.name, section: section),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typed = searchText(_search.text);

    return SettingsPageBody(
      title: l10n.dashboard,
      builder: (context, topics) {
        final found = typed.isEmpty ? null : _found(topics, typed);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // For the E2E flows: its hint is no label they can find
            Semantics(
              identifier: 'settings.search',
              container: true,
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.searchSettings,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: l10n.clear,
                          onPressed: () => setState(_search.clear),
                        ),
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
            const SizedBox(height: 16),
            if (found == null)
              for (final topic in topics)
                _TopicCard(topic: topic, onTap: () => _open(topic))
            else if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.noSettingsFound, textAlign: TextAlign.center),
              )
            else
              ...found,
          ],
        );
      },
    );
  }
}

class _TopicCard extends StatelessWidget {
  final SettingsTopic topic;
  final VoidCallback onTap;

  const _TopicCard({required this.topic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: 'settings.topic.${topic.id}',
      container: true,
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Image.asset(topic.picture, width: 44, height: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        topic.sections.map((s) => s.title).join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
