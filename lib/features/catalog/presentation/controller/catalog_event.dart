import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:equatable/equatable.dart';

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the first page of these products: on opening, new words, another
/// filter, a pull, a retry.
class LoadCatalogEvent extends CatalogEvent {
  final CatalogQuery query;

  const LoadCatalogEvent([this.query = const CatalogQuery()]);

  @override
  List<Object?> get props => [query];
}

/// Reads the next page as the list is scrolled.
class LoadMoreCatalogEvent extends CatalogEvent {
  const LoadMoreCatalogEvent();
}

/// The form saved this product: the list shows it.
class CatalogProductSavedEvent extends CatalogEvent {
  final CatalogProduct product;

  const CatalogProductSavedEvent(this.product);

  @override
  List<Object?> get props => [product];
}

/// Adds a product, or edits one: the form's Save.
class SaveCatalogProductEvent extends CatalogEvent {
  final CatalogDraft draft;

  const SaveCatalogProductEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// The page said why a next page failed.
class ClearCatalogFailureEvent extends CatalogEvent {
  const ClearCatalogFailureEvent();
}
