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
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The catalog the shops choose their products from (the owner's ask,
/// 2026-12-23), 10 at a time as the list is scrolled, found by a name or a
/// barcode. A tap on a product, or on +, opens its form, which closes with
/// the product saved.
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
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _load() =>
      context.read<CatalogBloc>().add(LoadCatalogEvent(_search.text.trim()));

  /// Asks once the manager stops typing.
  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final words = _search.text.trim();
      if (words != context.read<CatalogBloc>().state.query.search) _load();
    });
  }

  Future<void> _openForm([CatalogProduct? product]) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.catalogProduct, arguments: product);
    if (mounted && saved is CatalogProduct) {
      context.read<CatalogBloc>().add(CatalogProductSavedEvent(saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalog),
        backgroundColor: isDark ? Colors.black : CatalogScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: Semantics(
        identifier: 'catalog.new',
        container: true,
        child: FloatingActionButton(
          onPressed: _openForm,
          backgroundColor: CatalogScreen._orange,
          tooltip: l10n.addProduct,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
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
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, CatalogState state) {
    final l10n = AppLocalizations.of(context)!;
    const progress = Center(
      child: CircularProgressIndicator(color: CatalogScreen._orange),
    );

    if (state.status == CatalogStatus.loading) return progress;
    if (state.status == CatalogStatus.error) {
      return OrdersFailure(message: state.errorMessage ?? '', onRetry: _load);
    }
    if (state.products.isEmpty) {
      final quiet = Theme.of(context).colorScheme.onSurfaceVariant;
      final searched = state.query.search.isNotEmpty;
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
              onTap: () => _openForm(product),
            );
          },
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final CatalogProduct product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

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
