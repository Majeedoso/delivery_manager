import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The form of a store's product, as the store's own app has it: what the
/// catalog knows by the name being typed or by a barcode, the product sent,
/// and deleted.
class ProductFormBloc extends Bloc<ProductFormEvent, ProductFormState> {
  final GetCatalogUseCase getCatalog;
  final SaveMenuItemUseCase saveItem;
  final DeleteMenuItemUseCase deleteItem;

  /// Counts what the form asked for: an answer of the catalog to something
  /// older is dropped.
  int _requests = 0;

  ProductFormBloc({
    required this.getCatalog,
    required this.saveItem,
    required this.deleteItem,
  }) : super(const ProductFormState()) {
    on<SearchCatalogEvent>(_onSearchCatalog);
    on<FindBarcodeEvent>(_onFindBarcode);
    on<SaveProductEvent>(
      (event, emit) => _send(
        emit,
        () => saveItem(event.draft),
        (product) => ProductFormState(saved: product),
      ),
    );
    on<DeleteProductEvent>(
      (event, emit) => _send(
        emit,
        () => deleteItem(event.product),
        (_) => const ProductFormState(isDeleted: true),
      ),
    );
  }

  Future<void> _onSearchCatalog(
    SearchCatalogEvent event,
    Emitter<ProductFormState> emit,
  ) async {
    final request = ++_requests;
    if (event.words.length < 2) return emit(const ProductFormState());

    final result = await getCatalog(
      CatalogQuery(search: event.words, forShops: true),
    );
    if (request != _requests) return;
    // A help only: when it fails, the name is typed whole
    emit(
      ProductFormState(
        suggestions: result.fold(
          (_) => const [],
          (page) => page.products.take(5).toList(),
        ),
      ),
    );
  }

  Future<void> _onFindBarcode(
    FindBarcodeEvent event,
    Emitter<ProductFormState> emit,
  ) async {
    final request = ++_requests;
    final result = await getCatalog(
      CatalogQuery(search: event.barcode, forShops: true),
    );
    if (request != _requests) return;
    emit(
      result.fold((_) => const ProductFormState(), (page) {
        // (a name can hold these digits too)
        final barcode = cleanBarcode(event.barcode) ?? event.barcode;
        final found = page.products
            .where((product) => product.barcode == barcode)
            .firstOrNull;
        return ProductFormState(found: found, isUnknownBarcode: found == null);
      }),
    );
  }

  Future<void> _send<T>(
    Emitter<ProductFormState> emit,
    Future<Either<Failure, T>> Function() send,
    ProductFormState Function(T answer) done,
  ) async {
    if (state.isSaving) return;
    _requests++;
    emit(const ProductFormState(isSaving: true));
    final result = await send();
    emit(
      result.fold(
        (failure) => ProductFormState(actionFailure: failure.message),
        done,
      ),
    );
  }
}
