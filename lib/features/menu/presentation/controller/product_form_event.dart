import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:equatable/equatable.dart';

abstract class ProductFormEvent extends Equatable {
  const ProductFormEvent();

  @override
  List<Object?> get props => [];
}

/// Looks in the catalog for the name being typed; under two letters, what was
/// said of the last look-up goes.
class SearchCatalogEvent extends ProductFormEvent {
  final String words;

  const SearchCatalogEvent(this.words);

  @override
  List<Object?> get props => [words];
}

/// Looks in the catalog for the product with this barcode, scanned or typed.
class FindBarcodeEvent extends ProductFormEvent {
  final String barcode;

  const FindBarcodeEvent(this.barcode);

  @override
  List<Object?> get props => [barcode];
}

/// Adds a product or changes one: the form's Save.
class SaveProductEvent extends ProductFormEvent {
  final MenuItemDraft draft;

  const SaveProductEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// Deletes a product, once confirmed.
class DeleteProductEvent extends ProductFormEvent {
  final MenuRef product;

  const DeleteProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}
