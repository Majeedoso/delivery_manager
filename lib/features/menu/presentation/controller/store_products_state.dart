import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:equatable/equatable.dart';

class StoreProductsState extends Equatable {
  /// The products asked for, and the last page read.
  final ProductsQuery query;
  final MenuListStatus status;

  /// Each once, the newest first.
  final List<MenuItem> products;
  final bool hasMore;
  final bool isLoadingMore;

  /// A switch is on its way: nothing else changes until it is answered.
  final bool isSaving;

  /// Why the list could not be read.
  final String? errorMessage;

  /// Why a next page or a switch failed: the page stays, and says it once.
  final String? actionFailure;

  const StoreProductsState({
    required this.query,
    this.status = MenuListStatus.loading,
    this.products = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isSaving = false,
    this.errorMessage,
    this.actionFailure,
  });

  /// A copy with these changes; what is said once is not kept.
  StoreProductsState copyWith({
    ProductsQuery? query,
    List<MenuItem>? products,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isSaving,
    String? actionFailure,
  }) => StoreProductsState(
    query: query ?? this.query,
    status: status,
    products: products ?? this.products,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isSaving: isSaving ?? this.isSaving,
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
    isSaving,
    errorMessage,
    actionFailure,
  ];
}
