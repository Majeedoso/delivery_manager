import 'package:delivery_manager/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The catalog the shops choose their products from (the owner's ask,
/// 2026-12-23): the list, 10 at a time as it is scrolled, found by a name or
/// a barcode; and a product added or edited by the form. Each page holds its
/// own bloc.
class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final GetCatalogUseCase getCatalog;
  final SaveCatalogProductUseCase saveProduct;

  /// Counts the first pages asked for: an answer to older words, arriving
  /// late, is dropped.
  int _listRequest = 0;

  CatalogBloc({required this.getCatalog, required this.saveProduct})
    : super(const CatalogState()) {
    on<LoadCatalogEvent>(_onLoad);
    on<LoadMoreCatalogEvent>(_onLoadMore);
    on<CatalogProductSavedEvent>(_onSaved);
    on<SaveCatalogProductEvent>(_onSave);
    on<ClearCatalogFailureEvent>((event, emit) => emit(state.copyWith()));
  }

  Future<void> _onLoad(
    LoadCatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    final request = ++_listRequest;
    final query = event.query;
    emit(CatalogState(query: query));

    final result = await getCatalog(query);
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CatalogStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: CatalogStatus.loaded,
          products: page.products,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreCatalogEvent event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.status != CatalogStatus.loaded ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    final request = _listRequest;
    final next = state.query.nextPage();
    emit(state.copyWith(isLoadingMore: true));

    final result = await getCatalog(next);
    // Other words were typed meanwhile: their own first page is on its way
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, actionFailure: failure.message),
      ),
      (page) {
        // A product added meanwhile, shown first, comes again in its own place
        final shown = {for (final product in state.products) product.id};
        emit(
          state.copyWith(
            query: next,
            products: [
              ...state.products,
              ...page.products.where((product) => !shown.contains(product.id)),
            ],
            hasMore: page.hasMore,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  /// A product edited stays in its place; a new one comes first, where the
  /// manager sees it. One that left its category may have left a filtered
  /// list: the list is read again, or its next page would skip a product.
  void _onSaved(CatalogProductSavedEvent event, Emitter<CatalogState> emit) {
    final saved = event.product;
    final hasMoved = state.products.any(
      (product) =>
          product.id == saved.id &&
          product.storeCategoryId != saved.storeCategoryId,
    );
    if (state.status != CatalogStatus.loaded ||
        (hasMoved && state.query.isFiltered)) {
      return add(LoadCatalogEvent(state.query.firstPage()));
    }
    final isShown = state.products.any((product) => product.id == saved.id);
    emit(
      state.copyWith(
        products: [
          if (!isShown) saved,
          for (final product in state.products)
            product.id == saved.id ? saved : product,
        ],
      ),
    );
  }

  Future<void> _onSave(
    SaveCatalogProductEvent event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.isSaving) return;
    emit(const CatalogState(isSaving: true));
    final result = await saveProduct(event.draft);
    emit(
      result.fold(
        (failure) => CatalogState(actionFailure: failure.message),
        (product) => CatalogState(saved: product),
      ),
    );
  }
}
