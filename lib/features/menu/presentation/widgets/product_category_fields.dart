import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The category of a store's product: a kind of shops, which only shortens the
/// list, then one of its categories, "Other products" last.
class ProductCategoryFields extends StatelessWidget {
  /// The kind whose categories are listed; null for all of them.
  final int? kindId;

  /// [MenuItemDraft.otherProducts] for what has its place in no category; null
  /// until one is chosen.
  final int? categoryId;

  /// Called with both: another kind may not have the category chosen.
  final void Function(int? kindId, int? categoryId) onChosen;

  const ProductCategoryFields({
    super.key,
    required this.kindId,
    required this.categoryId,
    required this.onChosen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;

    return BlocBuilder<StoreCategoriesBloc, StoreCategoriesState>(
      builder: (context, shelves) {
        final isRead = shelves.status == StoreCategoriesStatus.loaded;
        final kinds = shelves.usedKinds;
        // Every kind while the product's category is not one of this kind's
        final shownKindId =
            kinds.any((kind) => kind.id == kindId) && _isOf(kindId, shelves)
            ? kindId
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isRead || kinds.isNotEmpty) ...[
              SearchDropdown(
                identifier: 'product.kind',
                label: l10n.kindOfStore,
                chosen: shownKindId,
                choices: {
                  null: l10n.allKinds,
                  for (final kind in kinds) kind.id: kind.nameIn(language),
                },
                alwaysShown: const {null},
                onChosen: isRead
                    ? (id) => onChosen(id, _isOf(id, shelves) ? categoryId : null)
                    : null,
              ),
              const SizedBox(height: 16),
            ],
            SearchDropdown(
              identifier: 'product.category',
              label: l10n.storeCategory,
              chosen: categoryId,
              choices: {
                for (final category in shelves.categories)
                  if (category.isOf(shownKindId))
                    category.id: category.nameIn(language),
                MenuItemDraft.otherProducts: l10n.otherProducts,
              },
              alwaysShown: const {MenuItemDraft.otherProducts},
              onChosen: isRead ? (id) => onChosen(shownKindId, id) : null,
              // (a product keeps its own while the list cannot be read)
              validator: (_) =>
                  categoryId == null ? l10n.storeCategoryRequired : null,
            ),
            if (shelves.status == StoreCategoriesStatus.error)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.categoriesNotRead,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.read<StoreCategoriesBloc>().add(
                      const LoadStoreCategoriesEvent(),
                    ),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  /// This kind has the category chosen: "Other products", or none yet, has its
  /// place in every one.
  bool _isOf(int? kindId, StoreCategoriesState shelves) =>
      categoryId == null ||
      categoryId == MenuItemDraft.otherProducts ||
      shelves.categories.any(
        (category) => category.id == categoryId && category.isOf(kindId),
      );
}
