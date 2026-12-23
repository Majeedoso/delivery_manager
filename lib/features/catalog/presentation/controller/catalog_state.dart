import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:equatable/equatable.dart';

enum CatalogStatus { loading, loaded, error }

class CatalogState extends Equatable {
  /// The products asked for, and the last page read.
  final CatalogQuery query;
  final CatalogStatus status;

  /// Each once.
  final List<CatalogProduct> products;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the list could not be read.
  final String? errorMessage;

  /// Why a next page or a save failed: the page stays, and says it once.
  final String? actionFailure;

  /// The form's: its product is on its way, then as the server kept it.
  final bool isSaving;
  final CatalogProduct? saved;

  const CatalogState({
    this.query = const CatalogQuery(),
    this.status = CatalogStatus.loading,
    this.products = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.actionFailure,
    this.isSaving = false,
    this.saved,
  });

  /// A copy of the list with these changes. The two reasons are not kept: each
  /// is said once.
  CatalogState copyWith({
    CatalogStatus? status,
    CatalogQuery? query,
    List<CatalogProduct>? products,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
    String? actionFailure,
  }) => CatalogState(
    query: query ?? this.query,
    status: status ?? this.status,
    products: products ?? this.products,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    errorMessage: errorMessage,
    actionFailure: actionFailure,
  );

  @override
  List<Object?> get props => [
    query,
    status,
    products,
    hasMore,
    isLoadingMore,
    errorMessage,
    actionFailure,
    isSaving,
    saved,
  ];
}
