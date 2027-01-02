import 'dart:io';

import 'package:delivery_manager/core/utils/search_text.dart';
import 'package:equatable/equatable.dart';

/// How the shops sell a product: by the piece, or by weight.
enum SaleUnit {
  piece,
  kg;

  /// The server's name for it; one this app does not know yet reads as the
  /// piece.
  static SaleUnit of(Object? name) =>
      values.asNameMap()[name] ?? SaleUnit.piece;
}

/// Where a product of the catalog stands (the owner's plan, 2027-01-02). The
/// shops read only the verified ones.
enum ProductStatus {
  /// Brought in from a file: nobody has compared it with the real product.
  imported('imported'),
  verified('verified'),

  /// Seen by a person, who has not written everything yet.
  toFinish('to_finish'),

  /// Taken off the catalog; its history stays.
  removed('removed');

  /// The server's name for it.
  final String key;

  const ProductStatus(this.key);

  /// One this app does not know yet reads as one nobody has verified.
  static ProductStatus of(Object? key) =>
      values.where((status) => status.key == key).firstOrNull ?? imported;
}

/// What a product may lack: the server's names. The products without a category
/// are [CatalogQuery.withoutCategory].
enum ProductLack { photo, brand, size }

/// Why a product is taken off the catalog.
enum ProductRemoval {
  wrong('wrong'),
  notSold('not_sold'),
  duplicate('duplicate');

  /// The server's name for it.
  final String key;

  const ProductRemoval(this.key);
}

/// What shops and customers read of a product: its name, its brand and its
/// size on one line, each once. The server writes the same one
/// (CatalogProduct::label): change them together.
String productLabel(String name, String? brand, String? size) {
  const other = r'[^\p{L}\p{N}]';
  var label = name;
  for (final part in [brand ?? '', size ?? '']) {
    // "1 L" is in "Cola 1l", and LU is not in "Lune"
    final words = searchText(part)
        .split(RegExp('$other+|(?<=\\p{N})(?=\\p{L})', unicode: true))
        .where((word) => word.isNotEmpty);
    if (words.isEmpty) continue;
    final written = RegExp(
      '(?<![\\p{L}\\p{N}])${words.join('$other*')}(?![\\p{L}\\p{N}])',
      unicode: true,
    );
    if (!written.hasMatch(searchText(label))) label = '$label $part'.trim();
  }
  return label;
}

/// A product of the catalog every shop chooses from. It never has a price:
/// each shop sets its own.
class CatalogProduct extends Equatable {
  /// Below 0 for one added on this phone that the server does not have yet.
  final int id;
  final ProductStatus status;

  /// As it is printed on the package; empty while nobody has written it.
  final String name;
  final String? brand;

  /// "500 g", "6 x 33 cl".
  final String? size;
  final String? nameAr;
  final SaleUnit unit;

  /// What one weighs, in grams, by the piece; null for one not weighed yet.
  final int? weightGrams;
  final String? barcode;
  final String? imageUrl;

  /// Its category among the shops'; null for one not sorted yet.
  final int? storeCategoryId;

  /// The file it came from, under the server's name (openfoodfacts, stock);
  /// null for one a person typed.
  final String? source;
  final DateTime? verifiedAt;

  const CatalogProduct({
    required this.id,
    this.status = ProductStatus.verified,
    required this.name,
    this.brand,
    this.size,
    this.nameAr,
    required this.unit,
    this.weightGrams,
    this.barcode,
    this.imageUrl,
    this.storeCategoryId,
    this.source,
    this.verifiedAt,
  });

  /// What shops and customers read; empty while nothing is written.
  String get label => productLabel(name, brand, size);

  /// Its photo is one of Open Food Facts that nobody has compared with the
  /// product yet: shops use it meanwhile.
  bool get hasUncheckedPhoto =>
      status != ProductStatus.verified &&
      (imageUrl ?? '').contains('/catalog/off/');

  @override
  List<Object?> get props => [
    id,
    status,
    name,
    brand,
    size,
    nameAr,
    unit,
    weightGrams,
    barcode,
    imageUrl,
    storeCategoryId,
    source,
    verifiedAt,
  ];
}

/// Which products are asked for: those whose name holds [search], or whose
/// barcode it is, 10 at a time.
class CatalogQuery extends Equatable {
  /// The [categoryId] that asks for the products without a category.
  static const withoutCategory = 0;

  final String search;

  /// Those that stand there; null for all of them.
  final ProductStatus? status;

  /// What a shop may use, whatever [status] says: the verified ones first,
  /// then those nobody has checked that have a name and a photo.
  final bool forShops;

  /// Those that lack this.
  final ProductLack? missing;

  /// Those that came from this file (the server's name for it, `none` for
  /// those a person typed).
  final String? source;

  /// Of this category only; null for all of them.
  final int? categoryId;

  /// Of the categories this kind of shops uses; null for all of them.
  final int? kindId;
  final int page;

  const CatalogQuery({
    this.search = '',
    this.status = ProductStatus.verified,
    this.forShops = false,
    this.missing,
    this.source,
    this.categoryId,
    this.kindId,
    this.page = 1,
  });

  bool get isFiltered => copyWith(search: '') != const CatalogQuery();

  /// These products from the first page, with what is given changed.
  CatalogQuery copyWith({
    String? search,
    ProductStatus? Function()? status,
    ProductLack? Function()? missing,
    String? Function()? source,
    int? Function()? categoryId,
    int? Function()? kindId,
    int page = 1,
  }) => CatalogQuery(
    search: search ?? this.search,
    status: status == null ? this.status : status(),
    forShops: forShops,
    missing: missing == null ? this.missing : missing(),
    source: source == null ? this.source : source(),
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    kindId: kindId == null ? this.kindId : kindId(),
    page: page,
  );

  CatalogQuery nextPage() => copyWith(page: page + 1);

  /// Whether a product of this list, changed so, may have left it.
  bool mayLose(CatalogProduct before, CatalogProduct after) =>
      (status != null && before.status != after.status) ||
      (missing != null && before != after) ||
      ((categoryId ?? kindId) != null &&
          before.storeCategoryId != after.storeCategoryId);

  @override
  List<Object?> get props => [
    search,
    status,
    forShops,
    missing,
    source,
    categoryId,
    kindId,
    page,
  ];
}

class CatalogPage extends Equatable {
  final List<CatalogProduct> products;
  final bool hasMore;

  const CatalogPage({required this.products, required this.hasMore});

  @override
  List<Object?> get props => [products, hasMore];
}

/// A product as the form sends it. A text left empty is none.
class CatalogDraft extends Equatable {
  /// The product as the form showed it; null for a new one.
  final CatalogProduct? shown;
  final ProductStatus status;

  /// Why, for one being taken off the catalog.
  final ProductRemoval? removal;
  final String name;
  final String brand;
  final String size;
  final String nameAr;
  final SaleUnit unit;

  /// Null for a product by weight, or not weighed yet.
  final int? weightGrams;

  final String barcode;
  final int? storeCategoryId;

  /// A photo just taken or picked; null keeps the one it has.
  final File? photo;

  /// The manager removed the photo.
  final bool withoutPhoto;

  const CatalogDraft({
    this.shown,
    this.status = ProductStatus.verified,
    this.removal,
    required this.name,
    this.brand = '',
    this.size = '',
    this.nameAr = '',
    required this.unit,
    this.weightGrams,
    this.barcode = '',
    this.storeCategoryId,
    this.photo,
    this.withoutPhoto = false,
  });

  /// A product as it is: only where it stands changes, and its category when
  /// one is given.
  CatalogDraft.of(
    CatalogProduct product, {
    this.status = ProductStatus.verified,
    this.removal,
    int? storeCategoryId,
  }) : shown = product,
       name = product.name,
       brand = product.brand ?? '',
       size = product.size ?? '',
       nameAr = product.nameAr ?? '',
       unit = product.unit,
       weightGrams = product.weightGrams,
       barcode = product.barcode ?? '',
       storeCategoryId = storeCategoryId ?? product.storeCategoryId,
       photo = null,
       withoutPhoto = false;

  /// This new product said of one the catalog already has: what was left empty
  /// stays as it was.
  CatalogDraft onto(CatalogProduct product) {
    String or(String typed, String? was) => typed.isEmpty ? was ?? '' : typed;
    return CatalogDraft(
      shown: product,
      status: status,
      name: or(name, product.name),
      brand: or(brand, product.brand),
      size: or(size, product.size),
      nameAr: or(nameAr, product.nameAr),
      unit: unit,
      weightGrams: unit == SaleUnit.piece
          ? weightGrams ?? product.weightGrams
          : null,
      barcode: or(barcode, product.barcode),
      storeCategoryId: storeCategoryId ?? product.storeCategoryId,
      photo: photo,
    );
  }

  @override
  List<Object?> get props => [
    shown,
    status,
    removal,
    name,
    brand,
    size,
    nameAr,
    unit,
    weightGrams,
    barcode,
    storeCategoryId,
    photo?.path,
    withoutPhoto,
  ];
}
