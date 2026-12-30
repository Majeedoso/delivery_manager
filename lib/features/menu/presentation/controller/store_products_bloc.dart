import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A store's products in the manager's hands (the owner's ask, 2026-12-30):
/// the newest first, 10 at a time as the list is scrolled, found by their
/// name. A product changed is shown in its place, for the list to stay where
/// it was scrolled to.
class StoreProductsBloc extends Bloc<StoreProductsEvent, StoreProductsState> {
  final int restaurantId;
  final GetProductsUseCase getProducts;
  final SaveMenuItemUseCase saveItem;

  /// Counts the first pages asked for: an answer to older words, arriving
  /// late, is dropped.
  int _listRequest = 0;

  StoreProductsBloc({
    required this.restaurantId,
    required this.getProducts,
    required this.saveItem,
  }) : super(
         StoreProductsState(query: ProductsQuery(restaurantId: restaurantId)),
       ) {
    on<LoadProductsEvent>(_onLoad);
    on<LoadMoreProductsEvent>(_onLoadMore);
    on<SwitchProductEvent>(_onSwitch);
    on<ProductChangedEvent>(_onChanged);
  }

  Future<void> _onLoad(
    LoadProductsEvent event,
    Emitter<StoreProductsState> emit,
  ) async {
    final request = ++_listRequest;
    final query = ProductsQuery(
      restaurantId: restaurantId,
      search: event.search,
    );
    emit(StoreProductsState(query: query));

    final result = await getProducts(query);
    if (request != _listRequest) return;
    emit(
      result.fold(
        (failure) => StoreProductsState(
          query: query,
          status: MenuListStatus.error,
          errorMessage: failure.message,
        ),
        (page) => StoreProductsState(
          query: query,
          status: MenuListStatus.loaded,
          products: page.products,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreProductsEvent event,
    Emitter<StoreProductsState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    final request = _listRequest;
    final next = state.query.nextPage();
    emit(state.copyWith(isLoadingMore: true));

    final result = await getProducts(next);
    // Other words were typed meanwhile: their own first page is on its way
    if (request != _listRequest) return;
    emit(
      result.fold(
        (failure) => state.copyWith(
          isLoadingMore: false,
          actionFailure: failure.message,
        ),
        (page) {
          // A product added or deleted meanwhile moved the pages
          final shown = {for (final product in state.products) product.id};
          return state.copyWith(
            query: next,
            products: [
              ...state.products,
              for (final product in page.products)
                if (!shown.contains(product.id)) product,
            ],
            hasMore: page.hasMore,
            isLoadingMore: false,
          );
        },
      ),
    );
  }

  /// Shown at once, and put back if the server refuses it.
  Future<void> _onSwitch(
    SwitchProductEvent event,
    Emitter<StoreProductsState> emit,
  ) async {
    if (state.isSaving) return;
    List<MenuItem> switched(bool isOn) => [
      for (final product in state.products)
        product.id == event.id ? product.withAvailable(isOn) : product,
    ];
    emit(state.copyWith(products: switched(event.isOn), isSaving: true));

    final result = await saveItem(
      MenuItemDraft(
        restaurantId: restaurantId,
        id: event.id,
        isAvailable: event.isOn,
      ),
    );
    emit(
      state.copyWith(
        products: switched(result.isRight() ? event.isOn : !event.isOn),
        isSaving: false,
        actionFailure: result.fold((failure) => failure.message, (_) => null),
      ),
    );
  }

  void _onChanged(
    ProductChangedEvent event,
    Emitter<StoreProductsState> emit,
  ) {
    final products = [
      for (final product in state.products)
        if (product.id != event.id) product else ?event.product,
    ];
    emit(
      state.copyWith(
        products: products,
        // The products after a deleted one moved up: the last page is read
        // again, or the one that came onto it would never be shown
        query: event.product != null
            ? null
            : ProductsQuery(
                restaurantId: restaurantId,
                search: state.query.search,
                page: products.length ~/ 10,
              ),
      ),
    );
  }
}
