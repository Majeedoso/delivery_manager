import 'dart:async';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_row_card.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/product_labels.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tell_owner_button.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A store's products in the manager's hands (the owner's ask, 2026-12-30):
/// the newest first, found by their name. A tap on one opens its form, the +
/// adds one, and the bell writes to the owner.
class StoreProductsScreen extends StatefulWidget {
  final Place place;

  const StoreProductsScreen({super.key, required this.place});

  @override
  State<StoreProductsScreen> createState() => _StoreProductsScreenState();
}

class _StoreProductsScreenState extends State<StoreProductsScreen> {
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

  StoreProductsBloc get _bloc => context.read<StoreProductsBloc>();

  void _load() => _bloc.add(LoadProductsEvent(_search.text.trim()));

  /// Asks once the manager stops typing.
  void _onSearch(String _) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (_search.text.trim() != _bloc.state.query.search) _load();
    });
  }

  Future<void> _open([MenuItem? product]) async {
    // The search would get the focus back on return, and its keyboard
    FocusManager.instance.primaryFocus?.unfocus();
    final changed = await Navigator.of(context).pushNamed(
      AppRoutes.placeProduct,
      arguments: (place: widget.place, product: product),
    );
    if (!mounted) return;
    if (product == null) {
      // Several may have been added, which come first
      _load();
    } else if (changed case (product: final MenuItem? saved)) {
      _bloc.add(ProductChangedEvent(product.id, saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: menuAppBar(
        context,
        widget.place.name,
        actions: [TellOwnerButton(placeId: widget.place.id)],
      ),
      floatingActionButton: MenuAddButton(
        tooltip: l10n.addProduct,
        onPressed: _open,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _search,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<StoreProductsBloc, StoreProductsState>(
              listenWhen: (previous, current) =>
                  current.actionFailure != null &&
                  previous.actionFailure != current.actionFailure,
              listener: (context, state) =>
                  ErrorSnackBar.show(context, state.actionFailure),
              builder: (context, state) => switch (state.status) {
                MenuListStatus.loading => _progress,
                MenuListStatus.error => OrdersFailure(
                  message: state.errorMessage ?? '',
                  onRetry: _load,
                ),
                MenuListStatus.loaded => _list(l10n, state),
              },
            ),
          ),
        ],
      ),
    );
  }

  static const _progress = Center(
    child: CircularProgressIndicator(color: ThemeColors.brandOrange),
  );

  Widget _list(AppLocalizations l10n, StoreProductsState state) =>
      LoadMoreOnScroll(
        hasMore: state.hasMore,
        isLoadingMore: state.isLoadingMore,
        itemCount: state.products.length,
        onLoadMore: () => _bloc.add(const LoadMoreProductsEvent()),
        child: RefreshIndicator(
          color: ThemeColors.brandOrange,
          onRefresh: () async => _load(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // The last card stays clear of the + button
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              if (state.products.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 72),
                  child: Text(
                    state.query.search.isEmpty
                        ? l10n.noProductsYet
                        : l10n.noProductsFound,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final product in state.products)
                MenuRowCard(
                  key: ValueKey(product.id),
                  id: product.id,
                  name: product.name,
                  photoUrl: product.photoUrl,
                  icon: Icons.shopping_basket_outlined,
                  details: productPriceText(l10n, product),
                  isOn: product.isAvailable,
                  switchLabel: l10n.itemAvailable,
                  offText: l10n.itemUnavailable,
                  isSaving: state.isSaving,
                  onTap: () => _open(product),
                  onSwitched: (isOn) =>
                      _bloc.add(SwitchProductEvent(product.id, isOn)),
                ),
              if (state.isLoadingMore)
                const Padding(padding: EdgeInsets.all(16), child: _progress),
            ],
          ),
        ),
      );
}
