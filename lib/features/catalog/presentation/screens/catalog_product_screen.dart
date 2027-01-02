import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_form_page.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a product to the shops' catalog, or edits one, from the office. It
/// closes with the product saved, or with true when a save was refused and the
/// form left: the product may not be what the list shows any more.
class CatalogProductScreen extends StatelessWidget {
  /// The product to edit; null for a new one.
  final CatalogProduct? product;

  /// The categories to choose from, and the kinds of shops that name some.
  final List<StoreCategory> categories;
  final List<Kind> kinds;

  /// The kind the categories open on.
  final int? kindId;

  const CatalogProductScreen({
    super.key,
    this.product,
    this.categories = const [],
    this.kinds = const [],
    this.kindId,
  });

  void _onState(BuildContext context, CatalogState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.saved case final saved?) {
      ErrorSnackBar.showConfirmation(
        context,
        AppLocalizations.of(context)!.productSaved,
      );
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<CatalogBloc, CatalogState>(
    listener: _onState,
    builder: (context, state) => ProductFormPage(
      product: product,
      categories: categories,
      kinds: kinds,
      kindId: kindId,
      actions: [
        if (product case final product?)
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.catalogChecks,
              arguments: (
                query: ChecksQuery(productId: product.id),
                of: product.label,
              ),
            ),
            tooltip: AppLocalizations.of(context)!.productHistory,
            icon: const Icon(Icons.history),
          ),
      ],
      isSaving: state.isSaving,
      leaveWith: state.actionFailure == null ? null : true,
      onSave: (draft) =>
          context.read<CatalogBloc>().add(SaveCatalogProductEvent(draft)),
    ),
  );
}
