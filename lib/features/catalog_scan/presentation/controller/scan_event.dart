import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:equatable/equatable.dart';

sealed class ScanEvent extends Equatable {
  const ScanEvent();

  @override
  List<Object?> get props => [];
}

/// Reads what the phone holds: as the page opens, and once the catalog or the
/// visit may have changed.
class OpenScanEvent extends ScanEvent {
  const OpenScanEvent();
}

/// A barcode read by the camera, or typed.
class CodeReadEvent extends ScanEvent {
  final String barcode;

  const CodeReadEvent(this.barcode);

  @override
  List<Object?> get props => [barcode];
}

/// "It is right": the product on the card is the one on the shelf.
class ConfirmProductEvent extends ScanEvent {
  /// For a product that has no category yet.
  final int? categoryId;

  /// The photo it has is not good: a new one is taken. One without any is
  /// taken anyway.
  final bool takesPhoto;

  const ConfirmProductEvent({this.categoryId, this.takesPhoto = false});

  @override
  List<Object?> get props => [categoryId, takesPhoto];
}

/// "Finish later": the barcode and a photo now, the rest at the office.
class FinishLaterEvent extends ScanEvent {
  const FinishLaterEvent();
}

/// "Skip": nothing is said of the product.
class CloseCardEvent extends ScanEvent {
  const CloseCardEvent();
}

/// The product's form, filled in.
class SaveDraftEvent extends ScanEvent {
  final CatalogDraft draft;

  /// The person said that it is not the product that reads the same.
  final bool isAnother;

  const SaveDraftEvent(this.draft, {this.isAnother = false});

  @override
  List<Object?> get props => [draft, isAnother];
}

/// The photo taken for the last check; null when none was.
class PhotoTakenEvent extends ScanEvent {
  final File? photo;

  const PhotoTakenEvent(this.photo);

  @override
  List<Object?> get props => [photo?.path];
}

/// Starts a visit, changes it or ends it.
class SaveVisitEvent extends ScanEvent {
  final ShopVisit visit;

  const SaveVisitEvent(this.visit);

  @override
  List<Object?> get props => [visit];
}
