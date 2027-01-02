import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/check_labels.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/paged_rows.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A list of the checks made in the shops (the owner's plan, 2027-01-02): those
/// that wait for a manager, the history of a product, or what was done during
/// a visit or in a shop. A tap on one tells it whole.
class CatalogChecksScreen extends StatelessWidget {
  final ChecksQuery query;

  /// The product or the shop they are of.
  final String? of;

  const CatalogChecksScreen({super.key, required this.query, this.of});

  bool get _isReview => query.state == CheckState.waiting;

  static Future<void> _open(BuildContext context, CatalogCheck check) async {
    final checks = context.read<PagedBloc<CatalogCheck>>();
    final decided = await Navigator.of(context).pushNamed(
      AppRoutes.catalogCheck,
      arguments: (
        check: check,
        categories: context.read<StoreCategoriesBloc>().state.categories,
      ),
    );
    if (context.mounted && decided == true) checks.add(const LoadRowsEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isReview
              ? l10n.toReview
              : query.productId != null
              ? l10n.productHistory
              : l10n.checks,
        ),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (of case final of?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(of, style: Theme.of(context).textTheme.titleMedium),
            ),
          Expanded(
            // (they name the category a check gives)
            child: BlocBuilder<StoreCategoriesBloc, StoreCategoriesState>(
              builder: (context, shelves) => switch (shelves.status) {
                StoreCategoriesStatus.loading => const Center(
                  child: CircularProgressIndicator(
                    color: ThemeColors.brandOrange,
                  ),
                ),
                StoreCategoriesStatus.error => OrdersFailure(
                  message: shelves.errorMessage ?? '',
                  onRetry: () => context.read<StoreCategoriesBloc>().add(
                    const LoadStoreCategoriesEvent(),
                  ),
                ),
                StoreCategoriesStatus.loaded => PagedRows<CatalogCheck>(
                  empty: _isReview ? l10n.nothingToReview : l10n.noChecks,
                  rowOf: (check) => _CheckCard(
                    check: check,
                    saysState: !_isReview,
                    onTap: () => _open(context, check),
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckCard extends StatelessWidget {
  final CatalogCheck check;

  /// Says what became of it, in a list that holds more than one kind.
  final bool saysState;
  final VoidCallback onTap;

  const _CheckCard({
    required this.check,
    required this.saysState,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final quiet = small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final result = checkResultText(l10n, check.result);
    final state = switch (check.state) {
      _ when !saysState => null,
      CheckState.applied => null,
      CheckState.waiting => l10n.toReview,
      CheckState.refused => l10n.checkRefused,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductPhoto(
                url:
                    check.after['image_url'] as String? ??
                    check.product?.imageUrl,
                size: 72,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      check.label.isEmpty ? l10n.withoutName : check.label,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      check.result != CheckResult.corrected ||
                              check.fields.isEmpty
                          ? result
                          : '$result: ${[for (final field in check.fields) checkFieldText(l10n, field)].join(' · ')}',
                      style: small,
                    ),
                    if (state != null)
                      Text(
                        state,
                        style: small?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(height: 4),
                    if (check.by case final by?) Text(by, style: quiet),
                    Text(checkTimeText(l10n, check.checkedAt), style: quiet),
                    if (check.shop case final shop?) Text(shop, style: quiet),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
