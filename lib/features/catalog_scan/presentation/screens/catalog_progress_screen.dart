import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/progress_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/check_labels.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// How far the catalog is verified (the owner's plan, 2027-01-02). Each number
/// opens the products, or the checks, that it counts.
class CatalogProgressScreen extends StatelessWidget {
  const CatalogProgressScreen({super.key});

  static void _load(BuildContext context) =>
      context.read<ProgressBloc>().add(const LoadProgressEvent());

  /// What is done there changes the numbers.
  static Future<void> _open(
    BuildContext context,
    String route,
    Object arguments,
  ) async {
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (context.mounted) _load(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalogProgress),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<ProgressBloc, ProgressState>(
        listenWhen: (_, state) =>
            state.failure != null && state.progress != null,
        listener: (context, state) =>
            ErrorSnackBar.show(context, state.failure),
        builder: (context, state) => switch (state) {
          ProgressState(:final progress?) => RefreshIndicator(
            color: ThemeColors.brandOrange,
            onRefresh: () async => _load(context),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: _numbers(context, l10n, progress),
            ),
          ),
          ProgressState(:final failure?) => OrdersFailure(
            message: failure,
            onRetry: () => _load(context),
          ),
          _ => const Center(
            child: CircularProgressIndicator(color: ThemeColors.brandOrange),
          ),
        },
      ),
    );
  }

  List<Widget> _numbers(
    BuildContext context,
    AppLocalizations l10n,
    CatalogProgress progress,
  ) {
    final theme = Theme.of(context);
    final title = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    final verified = progress.statuses[ProductStatus.verified] ?? 0;

    Widget row(String label, int number, String route, Object opens) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          title: Text(label),
          trailing: Text(
            numbers.format(number),
            style: theme.textTheme.titleMedium,
          ),
          onTap: () => _open(context, route, opens),
        );
    Widget products(String label, int number, CatalogQuery query) =>
        row(label, number, AppRoutes.catalog, query);
    Widget checks(String label, int number, ChecksQuery query, [String? of]) =>
        row(label, number, AppRoutes.catalogChecks, (query: query, of: of));

    /// A source or a category, with one button for each status it has.
    Widget part(String label, ProgressPart part, CatalogQuery query) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Wrap(
            spacing: 8,
            children: [
              for (final MapEntry(key: status, value: number)
                  in part.statuses.entries)
                if (number > 0)
                  ActionChip(
                    label: Text(
                      '${productStatusText(l10n, status)}: '
                      '${numbers.format(number)}',
                    ),
                    onPressed: () => _open(
                      context,
                      AppRoutes.catalog,
                      query.copyWith(status: () => status),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );

    List<Widget> section(String name, List<Widget> rows) => [
      if (rows.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(name, style: title),
        ...rows,
      ],
    ];

    return [
      Text(
        l10n.verifiedOf(
          numbers.format(verified),
          numbers.format(progress.total),
        ),
        style: title,
      ),
      const SizedBox(height: 12),
      LinearProgressIndicator(
        value: progress.total == 0 ? 0 : verified / progress.total,
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        color: ThemeColors.brandOrange,
      ),
      const SizedBox(height: 12),
      if (progress.waiting > 0)
        checks(
          l10n.toReview,
          progress.waiting,
          const ChecksQuery(state: CheckState.waiting),
        ),
      for (final status in ProductStatus.values)
        products(
          productStatusText(l10n, status),
          progress.statuses[status] ?? 0,
          CatalogQuery(status: status),
        ),
      ...section(l10n.verifiedLack, [
        for (final lack in ProductLack.values)
          products(
            productLackText(l10n, lack),
            progress.lacking[lack] ?? 0,
            CatalogQuery(missing: lack),
          ),
        products(
          l10n.withoutCategory,
          progress.withoutCategory,
          const CatalogQuery(categoryId: CatalogQuery.withoutCategory),
        ),
      ]),
      ...section(l10n.checks, [
        for (final result in CheckResult.values)
          checks(
            checkCountText(l10n, result),
            progress.results[result] ?? 0,
            ChecksQuery(result: result),
            checkCountText(l10n, result),
          ),
        checks(l10n.allChecks, progress.checks, const ChecksQuery()),
      ]),
      ...section(l10n.stores, [
        for (final shop in progress.places)
          checks(
            shop.name,
            shop.checks,
            ChecksQuery(place: shop.place, city: shop.city),
            shop.name,
          ),
      ]),
      ...section(l10n.productSources, [
        for (final source in progress.sources)
          part(
            productSourceText(l10n, source.source ?? 'none'),
            source,
            CatalogQuery(source: source.source ?? 'none'),
          ),
      ]),
      ...section(l10n.storeCategories, [
        for (final category in progress.categories)
          part(
            category.name ?? l10n.withoutCategory,
            category,
            CatalogQuery(
              categoryId: category.id ?? CatalogQuery.withoutCategory,
            ),
          ),
      ]),
    ];
  }
}
