import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:equatable/equatable.dart';

/// What a person said of a product, in front of it or at the office.
enum CheckResult {
  confirmed('confirmed'),
  corrected('corrected'),
  added('added'),
  toFinish('to_finish'),
  removed('removed');

  /// The server's name for it.
  final String key;

  const CheckResult(this.key);

  /// One this app does not know yet reads as a correction.
  static CheckResult of(Object? key) =>
      values.where((result) => result.key == key).firstOrNull ?? corrected;
}

/// What the phone knows of a barcode.
class FoundProduct extends Equatable {
  /// Null for one that is not in the catalog.
  final CatalogProduct? product;

  /// Its photo, taken here and not sent yet.
  final File? photo;

  /// When this person checked it: during this visit, or not long ago.
  final DateTime? checkedAt;

  const FoundProduct({this.product, this.photo, this.checkedAt});

  @override
  List<Object?> get props => [product, photo?.path, checkedAt];
}

/// "Superette Nour · Blida", which reads well from right to left too.
String shopName(String place, String? city) =>
    (city ?? '').isEmpty ? place : '$place · $city';

/// A visit to a shop to check its products: a name and a city, not a shop of
/// Hanya.
class ShopVisit extends Equatable {
  /// Made once on the phone.
  final String uuid;
  final String place;
  final String city;
  final String address;
  final String note;

  /// The barcodes read there.
  final int scanned;
  final DateTime startedAt;

  /// Null while it goes on.
  final DateTime? finishedAt;

  const ShopVisit({
    required this.uuid,
    required this.place,
    this.city = '',
    this.address = '',
    this.note = '',
    this.scanned = 0,
    required this.startedAt,
    this.finishedAt,
  });

  ShopVisit copyWith({
    String? place,
    String? city,
    String? address,
    String? note,
    DateTime? finishedAt,
  }) => ShopVisit(
    uuid: uuid,
    place: place ?? this.place,
    city: city ?? this.city,
    address: address ?? this.address,
    note: note ?? this.note,
    scanned: scanned,
    startedAt: startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
  );

  @override
  List<Object?> get props => [
    uuid,
    place,
    city,
    address,
    note,
    scanned,
    startedAt,
    finishedAt,
  ];
}

/// What was done during a visit.
class VisitSummary extends Equatable {
  /// The products checked, by what was said of them.
  final Map<CheckResult, int> results;
  final int photos;

  /// The checks the server does not have yet.
  final int waiting;

  const VisitSummary({
    this.results = const {},
    this.photos = 0,
    this.waiting = 0,
  });

  int get checked => results.values.fold(0, (sum, number) => sum + number);

  @override
  List<Object?> get props => [results, photos, waiting];
}

/// What the Scan page opens on, read from the phone alone.
class ScanDesk extends Equatable {
  /// When the phone last had the whole catalog; null until it was downloaded
  /// once.
  final DateTime? lastSync;

  /// What the product's form chooses from.
  final List<StoreCategory> categories;
  final List<Kind> kinds;

  /// The visit that goes on, and what was done in it.
  final ShopVisit? visit;
  final VisitSummary? summary;

  const ScanDesk({
    this.lastSync,
    this.categories = const [],
    this.kinds = const [],
    this.visit,
    this.summary,
  });

  @override
  List<Object?> get props => [lastSync, categories, kinds, visit, summary];
}

/// A check the server will not take, kept until the person decides.
class RefusedCheck extends Equatable {
  final String uuid;

  /// The product as it was written; empty for one without a name.
  final String label;
  final String? barcode;

  /// The server's words.
  final String reason;

  const RefusedCheck({
    required this.uuid,
    required this.label,
    this.barcode,
    required this.reason,
  });

  @override
  List<Object?> get props => [uuid, label, barcode, reason];
}

/// What this person's checks on the phone wait for.
class Outbox extends Equatable {
  /// Not sent yet.
  final int waiting;
  final List<RefusedCheck> refused;

  /// Sent, and kept by the server for a manager's decision.
  final int inReview;

  const Outbox({
    this.waiting = 0,
    this.refused = const [],
    this.inReview = 0,
  });

  /// Those the server does not have.
  int get unsent => waiting + refused.length;

  @override
  List<Object?> get props => [waiting, refused, inReview];
}

/// Why the phone and the server could not finish talking.
enum SyncProblem {
  offline,

  /// The session has ended: the person must sign in again.
  signedOut,

  /// The server could not do it now; the same may pass later.
  notNow,

  /// The server will never take this.
  refused,

  /// The phone could not write it: its storage is full.
  notKept,
}

class SyncException implements Exception {
  final SyncProblem problem;

  /// The server's words, when it said why.
  final String message;

  /// How long the server asks to wait.
  final Duration? wait;

  const SyncException(this.problem, {this.message = '', this.wait});
}
