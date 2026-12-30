import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:equatable/equatable.dart';

/// The form's last step, and nothing of the one before.
class ProductFormState extends Equatable {
  /// What the catalog knows by the name being typed.
  final List<CatalogProduct> suggestions;

  /// The catalog's product with the barcode just looked for.
  final CatalogProduct? found;

  /// The catalog has no product with the barcode looked for.
  final bool isUnknownBarcode;

  /// The product is on its way.
  final bool isSaving;

  /// The product just saved, as the server kept it.
  final MenuItem? saved;
  final bool isDeleted;

  /// Why it was not saved, or not deleted.
  final String? actionFailure;

  const ProductFormState({
    this.suggestions = const [],
    this.found,
    this.isUnknownBarcode = false,
    this.isSaving = false,
    this.saved,
    this.isDeleted = false,
    this.actionFailure,
  });

  @override
  List<Object?> get props => [
    suggestions,
    found,
    isUnknownBarcode,
    isSaving,
    saved,
    isDeleted,
    actionFailure,
  ];
}
