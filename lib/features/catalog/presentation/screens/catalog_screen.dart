import 'dart:async';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/core/widgets/scan_barcode_button.dart';
import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The catalog the shops choose their products from (the owner's ask,
/// 2026-12-23), 10 at a time as the list is scrolled, found by a name or a
/// barcode, typed or scanned, a kind of shops, a category, where the products
/// stand and what they lack. A tap on a product, or on +, opens its form,
/// which closes with the product saved. At the top: the scanner, the
/// categories, and what was checked in the shops.
class CatalogScreen extends StatefulWidget {
  /// The products it opens on.
  final CatalogQuery query;

  const CatalogScreen({super.key, this.query = const CatalogQuery()});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final _search = TextEditingController(text: widget.query.search);
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _show(widget.query);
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

  void _load() => _show(_query.copyWith(search: _search.text.trim()));

  void _show(CatalogQuery query) =>
      context.read<CatalogBloc>().add(LoadCatalogEvent(query));

  /// The words keep the filters; a whole barcode is one product, looked for
  /// wherever it stands.
  void _find() {
    final words = _search.text.trim();
    _show(
      cleanBarcode(words) == null
          ? _query.copyWith(search: words)
          : CatalogQuery(search: words, status: null),
    );
  }

  /// Asks once the manager stops typing.
  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (_search.text.trim() != _query.search) _find();
    });
  }

  void _onScanned(String digits) {
    _typing?.cancel();
    _search.text = digits;
    _find();
  }

  Future<void> _openForm([CatalogProduct? product]) async {
    final shelves = context.read<StoreCategoriesBloc>().state;
    final saved = await Navigator.of(
      context,
    ).pushNamed(
      AppRoutes.catalogProduct,
      arguments: (
        product: product,
        categories: shelves.categories,
        kinds: shelves.usedKinds,
        kindId: _query.kindId,
      ),
    );
    if (!mounted) return;
    if (saved is CatalogProduct) {
      context.read<CatalogBloc>().add(CatalogProductSavedEvent(saved));
    } else if (saved == true) {
      // Refused: someone else may have changed it
      _load();
    }
  }

  /// A page where the products change.
  Future<void> _openBeside(String route, [Object? arguments]) async {
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (mounted) _load();
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).pushNamed(AppRoutes.storeCategories);
    if (mounted) _loadCategories();
  }

  void _onCategories(BuildContext context, StoreCategoriesState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.status != StoreCategoriesStatus.loaded) return;
    // What the filters say may be gone since
    final isUsed = state.usedKinds.any((kind) => kind.id == _query.kindId);
    final kindId = isUsed ? _query.kindId : null;
    final categoryId = _keptCategory(state, _query.categoryId, kindId);
    if (kindId != _query.kindId || categoryId != _query.categoryId) {
      _show(
        _query.copyWith(kindId: () => kindId, categoryId: () => categoryId),
      );
    }
  }

  /// The category of the filter while this kind has it.
  static int? _keptCategory(
    StoreCategoriesState shelves,
    int? categoryId,
    int? kindId,
  ) => switch (categoryId) {
    CatalogQuery.withoutCategory => kindId == null ? categoryId : null,
    _ =>
      shelves.categories.any(
            (category) => category.id == categoryId && category.isOf(kindId),
          )
          ? categoryId
          : null,
  };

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
          if (ScanScreen.isOffered)
            IconButton(
              onPressed: () => _openBeside(AppRoutes.scan),
              tooltip: l10n.scan,
              icon: const Icon(Icons.qr_code_scanner),
            ),
          Semantics(
            identifier: 'catalog.categories',
            container: true,
            child: IconButton(
              onPressed: _openCategories,
              tooltip: l10n.storeCategories,
              icon: const Icon(Icons.category_outlined),
            ),
          ),
          Semantics(
            identifier: 'catalog.menu',
            container: true,
            child: PopupMenuButton<VoidCallback>(
              onSelected: (open) => open(),
              itemBuilder: (_) => [
                for (final (label, route, arguments) in [
                  (
                    l10n.toReview,
                    AppRoutes.catalogChecks,
                    (
                      query: const ChecksQuery(state: CheckState.waiting),
                      of: null,
                    ),
                  ),
                  (l10n.catalogProgress, AppRoutes.catalogProgress, null),
                  (l10n.visits, AppRoutes.catalogVisits, null),
                ])
                  PopupMenuItem(
                    value: () => _openBeside(route, arguments),
                    child: Text(label),
                  ),
              ],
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
                  suffixIcon: ScanBarcodeButton.forField(onScanned: _onScanned),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (hasCategories) ..._filters(l10n, state.query, shelves),
            _chips(l10n, state.query),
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
    final kinds = shelves.usedKinds;
    return [
      if (kinds.isNotEmpty)
        _filter(
          identifier: 'catalog.filter.kind',
          label: l10n.kindOfStore,
          chosen: query.kindId,
          choices: {
            null: l10n.allKinds,
            for (final kind in kinds) kind.id: kind.nameIn(language),
          },
          onChosen: (id) => _show(
            query.copyWith(
              categoryId: () => _keptCategory(shelves, query.categoryId, id),
              kindId: () => id,
            ),
          ),
        ),
      _filter(
        identifier: 'catalog.filter.category',
        label: l10n.storeCategory,
        chosen: query.categoryId,
        choices: {
          null: l10n.allCategories,
          // (a product without one is of no kind)
          if (query.kindId == null)
            CatalogQuery.withoutCategory: l10n.withoutCategory,
          for (final category in shelves.categories)
            if (category.isOf(query.kindId))
              category.id: category.nameIn(language),
        },
        onChosen: (id) => _show(query.copyWith(categoryId: () => id)),
      ),
    ];
  }

  /// Where the products stand, then what they lack, one of each, then the
  /// source the page was opened on.
  Widget _chips(AppLocalizations l10n, CatalogQuery query) {
    Widget chip(bool isChosen, Widget chip) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: isChosen ? _InSight(child: chip) : chip,
    );
    const stands = [
      ProductStatus.verified,
      ProductStatus.imported,
      ProductStatus.toFinish,
      ProductStatus.removed,
      null,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          for (final status in stands)
            chip(
              query.status == status,
              ChoiceChip(
                label: Text(
                  status == null ? l10n.all : productStatusText(l10n, status),
                ),
                selected: query.status == status,
                onSelected: (_) =>
                    _show(query.copyWith(status: () => status)),
              ),
            ),
          for (final lack in ProductLack.values)
            chip(
              query.missing == lack,
              FilterChip(
                label: Text(productLackText(l10n, lack)),
                selected: query.missing == lack,
                onSelected: (isChosen) => _show(
                  query.copyWith(missing: () => isChosen ? lack : null),
                ),
              ),
            ),
          if (query.source case final source?)
            chip(
              true,
              InputChip(
                label: Text(productSourceText(l10n, source)),
                deleteButtonTooltipMessage: l10n.remove,
                onDeleted: () => _show(query.copyWith(source: () => null)),
              ),
            ),
        ],
      ),
    );
  }

  /// One choice that narrows the list, "all of them" (null) first.
  Widget _filter({
    required String identifier,
    required String label,
    required int? chosen,
    required Map<int?, String> choices,
    required ValueChanged<int?> onChosen,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: SearchDropdown(
      identifier: identifier,
      label: label,
      chosen: chosen,
      choices: choices,
      alwaysShown: const {null},
      onChosen: onChosen,
    ),
  );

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

/// The chip chosen, brought into sight: their row is longer than a phone.
class _InSight extends StatefulWidget {
  final Widget child;

  const _InSight({required this.child});

  @override
  State<_InSight> createState() => _InSightState();
}

class _InSightState extends State<_InSight> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
                      product.label.isEmpty ? l10n.withoutName : product.label,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    if (product.status != ProductStatus.verified)
                      Text(
                        productStatusText(l10n, product.status),
                        style: quiet?.copyWith(fontWeight: FontWeight.bold),
                      ),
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
