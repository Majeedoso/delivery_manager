import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';

/// The catalog on a phone that scans (the owner's plan, 2027-01-02). All but
/// [send] and [pull] works without internet; those two throw a [SyncException].
abstract class BaseCatalogScanRepository {
  Future<ScanDesk> open();

  /// Looks for a barcode, and counts it in the visit that goes on.
  Future<FoundProduct> scan(String barcode);

  /// Another product that reads the same: name, brand and size.
  Future<CatalogProduct?> twinOf(CatalogDraft draft);

  /// Writes a check on the phone, in the visit that goes on, and gives its id.
  /// One that [awaitsPhoto] is not sent before [addPhoto], or the app's next
  /// start.
  Future<String> keep(CatalogDraft draft, {bool awaitsPhoto = false});

  /// The photo taken for a check; null when none was, after all.
  Future<void> addPhoto(String uuid, File? photo);

  /// Starts a visit, changes it or ends it.
  Future<void> saveVisit(ShopVisit visit);

  Future<Outbox> outbox();

  /// Sends the refused checks again with the others.
  Future<void> retryRefused();

  /// Gives up a refused check.
  Future<void> forget(String uuid);

  /// Sends the visits and the checks that wait, the oldest first: an event for
  /// each check settled.
  Stream<void> send();

  /// Brings what changed in the catalog since the last time, all of it the
  /// first time: the number of products read so far.
  Stream<int> pull();
}
