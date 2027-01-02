import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:equatable/equatable.dart';

/// What became of a check on the server.
enum CheckState {
  /// In the catalog.
  applied,

  /// Kept for a manager's decision.
  waiting,
  refused;

  /// One this app does not know yet reads as one that asks for nothing.
  static CheckState of(Object? name) => values.asNameMap()[name] ?? applied;
}

/// A check as the server keeps it: what a person said of a product, and what
/// became of it. It is the product's history too.
class CatalogCheck extends Equatable {
  final int id;
  final CheckResult result;
  final CheckState state;

  /// It waits because someone else changed the same thing meanwhile, not for
  /// want of the right to change the catalog.
  final bool isOpposed;
  final String? barcode;

  /// The fields it changes, by the server's names: what the catalog had, and
  /// what the person wrote.
  final Map<String, dynamic> before;
  final Map<String, dynamic> after;

  /// Those a manager took; null for all of them.
  final List<String>? taken;
  final String? note;

  /// By whom, when and in which shop.
  final String? by;
  final DateTime checkedAt;
  final String? shop;

  final String? decidedBy;
  final DateTime? decidedAt;
  final String? decisionNote;

  /// The product as the catalog has it now; null for a new one that waits.
  final CatalogProduct? product;

  const CatalogCheck({
    required this.id,
    required this.result,
    this.state = CheckState.applied,
    this.isOpposed = false,
    this.barcode,
    this.before = const {},
    this.after = const {},
    this.taken,
    this.note,
    this.by,
    required this.checkedAt,
    this.shop,
    this.decidedBy,
    this.decidedAt,
    this.decisionNote,
    this.product,
  });

  /// The fields of a product, as its form asks for them.
  static const _fields = [
    'image_url',
    'name',
    'brand',
    'size',
    'store_category_id',
    'unit',
    'weight_grams',
    'barcode',
    'name_ar',
  ];

  /// Those this check changes.
  List<String> get fields => [..._fields.where(after.containsKey)];

  /// What the catalog says now of this [field]; null for nothing.
  Object? now(String field) => switch (field) {
    'image_url' => product?.imageUrl,
    'name' => product?.name,
    'brand' => product?.brand,
    'size' => product?.size,
    'store_category_id' => product?.storeCategoryId,
    'unit' => product?.unit.name,
    'weight_grams' => product?.weightGrams,
    'barcode' => product?.barcode,
    'name_ar' => product?.nameAr,
    _ => null,
  };

  /// The product's name on one line: the catalog's, or what the person wrote of
  /// a new one; empty for one known by its barcode only.
  String get label =>
      product?.label ??
      productLabel(
        after['name'] as String? ?? '',
        after['brand'] as String?,
        after['size'] as String?,
      );

  @override
  List<Object?> get props => [
    id,
    result,
    state,
    isOpposed,
    barcode,
    before,
    after,
    taken,
    note,
    by,
    checkedAt,
    shop,
    decidedBy,
    decidedAt,
    decisionNote,
    product,
  ];
}

/// Which checks are asked for: those that wait the oldest first, the others
/// the newest first.
class ChecksQuery extends Equatable {
  final CheckState? state;
  final CheckResult? result;
  final int? productId;

  /// Those of this visit (its uuid).
  final String? visit;

  /// Those made in this shop, whatever the visit.
  final String? place;
  final String? city;

  const ChecksQuery({
    this.state,
    this.result,
    this.productId,
    this.visit,
    this.place,
    this.city,
  });

  @override
  List<Object?> get props => [state, result, productId, visit, place, city];
}

/// Some rows of a list read 10 at a time as it is scrolled.
class Rows<T> extends Equatable {
  final List<T> items;
  final bool hasMore;

  const Rows(this.items, {this.hasMore = false});

  @override
  List<Object?> get props => [items, hasMore];
}

/// A visit as the server keeps it, and what was done there.
class PastVisit extends Equatable {
  final ShopVisit visit;
  final VisitSummary summary;
  final String? by;

  const PastVisit({required this.visit, required this.summary, this.by});

  @override
  List<Object?> get props => [visit, summary, by];
}

/// A part of the catalog, and where its products stand: those of one [source],
/// or of one category ([id], [name]). The one without either holds those a
/// person typed, or those not sorted yet.
class ProgressPart extends Equatable {
  final String? source;
  final int? id;
  final String? name;
  final Map<ProductStatus, int> statuses;

  const ProgressPart({
    this.source,
    this.id,
    this.name,
    required this.statuses,
  });

  @override
  List<Object?> get props => [source, id, name, statuses];
}

/// A shop, and how many products were checked there.
class CheckedShop extends Equatable {
  final String place;
  final String? city;
  final int checks;

  const CheckedShop({required this.place, this.city, required this.checks});

  String get name => shopName(place, city);

  @override
  List<Object?> get props => [place, city, checks];
}

/// How far the catalog is verified.
class CatalogProgress extends Equatable {
  final Map<ProductStatus, int> statuses;
  final List<ProgressPart> sources;
  final List<ProgressPart> categories;

  /// What the verified products still lack.
  final Map<ProductLack, int> lacking;
  final int withoutCategory;

  /// The checks made, by what was said, and those that wait for a decision.
  final Map<CheckResult, int> results;
  final int waiting;
  final List<CheckedShop> places;

  const CatalogProgress({
    this.statuses = const {},
    this.sources = const [],
    this.categories = const [],
    this.lacking = const {},
    this.withoutCategory = 0,
    this.results = const {},
    this.waiting = 0,
    this.places = const [],
  });

  /// The products to have verified: one taken off is not work to do.
  int get total =>
      statuses.values.fold(0, (sum, number) => sum + number) -
      (statuses[ProductStatus.removed] ?? 0);

  int get checks => results.values.fold(0, (sum, number) => sum + number);

  @override
  List<Object?> get props => [
    statuses,
    sources,
    categories,
    lacking,
    withoutCategory,
    results,
    waiting,
    places,
  ];
}
