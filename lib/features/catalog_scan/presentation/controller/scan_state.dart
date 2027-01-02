import 'package:delivery_manager/core/utils/barcode.dart' as barcodes;
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:equatable/equatable.dart';

/// The last product in front of the camera.
class ScanCard extends Equatable {
  final String barcode;
  final FoundProduct found;

  const ScanCard(this.barcode, this.found);

  /// A shop prints this code for itself: the catalog takes none.
  bool get isShopCode =>
      found.product == null && barcodes.isShopCode(barcode);

  /// Whether the next product waits: this one is to be compared with what the
  /// phone says, or added.
  bool get awaitsAnswer => switch (found.product?.status) {
    null => !isShopCode,
    ProductStatus.imported || ProductStatus.toFinish => found.checkedAt == null,
    ProductStatus.verified || ProductStatus.removed => false,
  };

  @override
  List<Object?> get props => [barcode, found];
}

/// A check just written on the phone.
class KeptCheck extends Equatable {
  final String uuid;

  /// The product, as the page names it.
  final String label;

  const KeptCheck({required this.uuid, required this.label});

  @override
  List<Object?> get props => [uuid, label];
}

class ScanState extends Equatable {
  /// Null until the phone's database has answered.
  final ScanDesk? desk;
  final ScanCard? card;

  /// The check whose photo is to be taken now.
  final String? photoOf;

  /// A product that reads the same as the new one being saved.
  final CatalogProduct? twin;
  final KeptCheck? kept;

  /// The last category given: one shelf holds one kind of product.
  final int? categoryId;

  /// The phone could not read or write its database.
  final bool hasFailed;

  const ScanState({
    this.desk,
    this.card,
    this.photoOf,
    this.twin,
    this.kept,
    this.categoryId,
    this.hasFailed = false,
  });

  /// What was told once, the [twin] and the failure, is not told again.
  ScanState copyWith({
    ScanDesk? desk,
    ScanCard? Function()? card,
    String? Function()? photoOf,
    CatalogProduct? twin,
    KeptCheck? kept,
    int? categoryId,
    bool hasFailed = false,
  }) => ScanState(
    desk: desk ?? this.desk,
    card: card == null ? this.card : card(),
    photoOf: photoOf == null ? this.photoOf : photoOf(),
    twin: twin,
    kept: kept ?? this.kept,
    categoryId: categoryId ?? this.categoryId,
    hasFailed: hasFailed,
  );

  @override
  List<Object?> get props => [
    desk,
    card,
    photoOf,
    twin,
    kept,
    categoryId,
    hasFailed,
  ];
}
