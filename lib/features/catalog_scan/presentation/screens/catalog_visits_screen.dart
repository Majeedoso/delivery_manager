import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/check_labels.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/paged_rows.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The visits to the shops where the catalog was checked, the last one first
/// (the owner's plan, 2027-01-02). A tap opens the checks made there.
class CatalogVisitsScreen extends StatelessWidget {
  const CatalogVisitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.visits),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: PagedRows<PastVisit>(
        empty: l10n.noVisits,
        rowOf: (visit) => _VisitCard(visit),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  final PastVisit past;

  const _VisitCard(this.past);

  /// "Sep 30, 2026 10:00 – 12:30", or that it goes on.
  static String _when(AppLocalizations l10n, ShopVisit visit) {
    final start = checkTimeText(l10n, visit.startedAt);
    final end = visit.finishedAt;
    if (end == null) return '$start · ${l10n.visitGoesOn}';
    return DateUtils.isSameDay(visit.startedAt, end)
        ? '$start – ${DateFormat.Hm(l10n.localeName).format(end)}'
        : '$start – ${checkTimeText(l10n, end)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final PastVisit(:visit, :summary, :by) = past;
    final shop = shopName(visit.place, visit.city);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.catalogChecks,
          arguments: (query: ChecksQuery(visit: visit.uuid), of: shop),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(shop, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                [
                  '${l10n.visitScanned}: ${visit.scanned}',
                  for (final MapEntry(key: result, value: count)
                      in summary.results.entries)
                    if (count > 0) '${checkCountText(l10n, result)}: $count',
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(_when(l10n, visit), style: quiet),
              for (final words in [by ?? '', visit.address, visit.note])
                if (words.isNotEmpty) Text(words, style: quiet),
            ],
          ),
        ),
      ),
    );
  }
}
