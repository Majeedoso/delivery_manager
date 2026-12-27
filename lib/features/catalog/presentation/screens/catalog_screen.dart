import 'dart:async';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The catalog the shops choose their products from (the owner's ask,
/// 2026-12-23), 10 at a time as the list is scrolled, found by a name or a
/// barcode, a category or a kind of shops. A tap on a product, or on +, opens
/// its form, which closes with the product saved; the icon at the top opens
/// the categories.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _search = TextEditingController();
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _loadCategories() =>
      context.read<StoreCategoriesBloc>().add(const LoadStoreCategoriesEvent());

  CatalogQuery get _query => context.read<CatalogBloc>().state.query;

  void _load() =>
      _filter(categoryId: _query.categoryId, kindId: _query.kindId);

  void _filter({required int? categoryId, required int? kindId}) =>
      context.read<CatalogBloc>().add(
        LoadCatalogEvent(
          CatalogQuery(
            search: _search.text.trim(),
            categoryId: categoryId,
            kindId: kindId,
          ),
        ),
      );

  /// Asks once the manager stops typing.
  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (_search.text.trim() != _query.search) _load();
    });
  }

  Future<void> _openForm([CatalogProduct? product]) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(
      AppRoutes.catalogProduct,
      arguments: (
        product: product,
        categories: context.read<StoreCategoriesBloc>().state.categories,
      ),
    );
    if (mounted && saved is CatalogProduct) {
      context.read<CatalogBloc>().add(CatalogProductSavedEvent(saved));
    }
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).pushNamed(AppRoutes.storeCategories);
    if (mounted) _loadCategories();
  }

  void _onCategories(BuildContext context, StoreCategoriesState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    // The filter's category was deleted meanwhile
    final chosen = _query.categoryId;
    if (state.status == StoreCategoriesStatus.loaded &&
        chosen != null &&
        chosen != CatalogQuery.withoutCategory &&
        state.categories.every((category) => category.id != chosen)) {
      _filter(categoryId: null, kindId: _query.kindId);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<StoreCategoriesBloc, StoreCategoriesState>(
        listener: _onCategories,
        builder: _page,
      );

  Widget _page(BuildContext context, StoreCategoriesState shelves) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasCategories = shelves.status == StoreCategoriesStatus.loaded;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalog),
        backgroundColor: isDark ? Colors.black : CatalogScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Semantics(
            identifier: 'catalog.categories',
            container: true,
            child: IconButton(
              onPressed: _openCategories,
              tooltip: l10n.storeCategories,
              icon: const Icon(Icons.category_outlined),
            ),
          ),
        ],
      ),
      // (a product's form needs the categories)
      floatingActionButton: hasCategories
          ? Semantics(
              identifier: 'catalog.new',
              container: true,
              child: FloatingActionButton(
                onPressed: _openForm,
                backgroundColor: CatalogScreen._orange,
                tooltip: l10n.addProduct,
                child: const Icon(Icons.add, color: Colors.white),
              ),
            )
          : null,
      body: BlocConsumer<CatalogBloc, CatalogState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
            previous.actionFailure != current.actionFailure,
        listener: (context, state) {
          ErrorSnackBar.show(context, state.actionFailure);
          context.read<CatalogBloc>().add(const ClearCatalogFailureEvent());
        },
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                controller: _search,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: l10n.searchCatalog,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (hasCategories) ..._filters(l10n, state.query, shelves),
            Expanded(child: _content(context, state, shelves)),
          ],
        ),
      ),
    );
  }

  List<Widget> _filters(
    AppLocalizations l10n,
    CatalogQuery query,
    StoreCategoriesState shelves,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    return [
      _Filter(
        identifier: 'catalog.filter.category',
        chosen: query.categoryId,
        choices: {
          null: l10n.allCategories,
          CatalogQuery.withoutCategory: l10n.withoutCategory,
          for (final category in shelves.categories)
            category.id: category.nameIn(language),
        },
        onChosen: (id) => _filter(categoryId: id, kindId: query.kindId),
      ),
      if (shelves.kinds.length > 1)
        _Filter(
          identifier: 'catalog.filter.kind',
          chosen: query.kindId,
          choices: {
            null: l10n.allStores,
            for (final kind in shelves.kinds) kind.id: kind.nameIn(language),
          },
          onChosen: (id) => _filter(categoryId: query.categoryId, kindId: id),
        ),
    ];
  }

  Widget _content(
    BuildContext context,
    CatalogState state,
    StoreCategoriesState shelves,
  ) {
    final l10n = AppLocalizations.of(context)!;
    const progress = Center(
      child: CircularProgressIndicator(color: CatalogScreen._orange),
    );

    if (shelves.status == StoreCategoriesStatus.error) {
      return OrdersFailure(
        message: shelves.errorMessage ?? '',
        onRetry: _loadCategories,
      );
    }
    if (state.status == CatalogStatus.loading ||
        shelves.status == StoreCategoriesStatus.loading) {
      return progress;
    }
    if (state.status == CatalogStatus.error) {
      return OrdersFailure(message: state.errorMessage ?? '', onRetry: _load);
    }
    if (state.products.isEmpty) {
      final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
      final searched =
          state.query.search.isNotEmpty || state.query.isFiltered;
      return RefreshIndicator(
        color: CatalogScreen._orange,
        onRefresh: () async => _load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
          children: [
            Icon(Icons.shopping_basket_outlined, size: 48, color: quiet),
            const SizedBox(height: 12),
            Text(
              searched ? l10n.noProductsFound : l10n.catalogEmpty,
              textAlign: TextAlign.center,
            ),
            if (!searched) ...[
              const SizedBox(height: 8),
              Text(
                l10n.catalogEmptyHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: quiet),
              ),
            ],
          ],
        ),
      );
    }

    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: state.products.length,
      onLoadMore: () =>
          context.read<CatalogBloc>().add(const LoadMoreCatalogEvent()),
      child: RefreshIndicator(
        color: CatalogScreen._orange,
        onRefresh: () async => _load(),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          // The last card stays clear of the + button
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          itemCount: state.products.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.products.length) {
              return const Padding(padding: EdgeInsets.all(16), child: progress);
            }
            final product = state.products[index];
            return _ProductCard(
              product: product,
              category: [
                for (final category in shelves.categories)
                  if (category.id == product.storeCategoryId)
                    category.nameIn(
                      Localizations.localeOf(context).languageCode,
                    ),
              ].firstOrNull,
              onTap: () => _openForm(product),
            );
          },
        ),
      ),
    );
  }
}

/// One choice that narrows the list, "all of them" (null) first.
class _Filter extends StatelessWidget {
  final String identifier;
  final int? chosen;
  final Map<int?, String> choices;
  final ValueChanged<int?> onChosen;

  const _Filter({
    required this.identifier,
    required this.chosen,
    required this.choices,
    required this.onChosen,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Semantics(
      identifier: identifier,
      container: true,
      child: InputDecorator(
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12),
          border: OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: choices.containsKey(chosen) ? chosen : null,
            isExpanded: true,
            items: [
              for (final MapEntry(:key, :value) in choices.entries)
                DropdownMenuItem(value: key, child: Text(value)),
            ],
            onChanged: onChosen,
          ),
        ),
      ),
    ),
  );
}

class _ProductCard extends StatelessWidget {
  final CatalogProduct product;

  /// Its category's name; null for one not sorted yet.
  final String? category;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductPhoto(url: product.imageUrl, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(category ?? l10n.withoutCategory, style: quiet),
                    Text(
                      switch (product.unit) {
                        SaleUnit.piece => l10n.soldByPiece,
                        SaleUnit.kg => l10n.soldByWeight,
                      },
                      style: quiet,
                    ),
                    if (product.barcode case final barcode?)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.barcodeIs(barcode), style: quiet),
                      ),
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
