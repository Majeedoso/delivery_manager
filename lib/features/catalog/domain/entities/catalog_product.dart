import 'dart:io';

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

/// A product of the catalog every shop chooses from. It never has a price:
/// each shop sets its own.
class CatalogProduct extends Equatable {
  final int id;
  final String name;
  final SaleUnit unit;

  /// What one weighs, in grams, by the piece; null for one not weighed yet.
  final int? weightGrams;
  final String? barcode;
  final String? imageUrl;

  /// Its category among the shops'; null for one not sorted yet.
  final int? storeCategoryId;

  const CatalogProduct({
    required this.id,
    required this.name,
    required this.unit,
    this.weightGrams,
    this.barcode,
    this.imageUrl,
    this.storeCategoryId,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    weightGrams,
    barcode,
    imageUrl,
    storeCategoryId,
  ];
}

/// Which products are asked for: those whose name holds [search], or whose
/// barcode it is, 10 at a time.
class CatalogQuery extends Equatable {
  /// The [categoryId] that asks for the products without a category.
  static const withoutCategory = 0;

  final String search;

  /// Of this category only; null for all of them.
  final int? categoryId;

  /// Of the categories this kind of shops uses; null for all of them.
  final int? kindId;
  final int page;

  const CatalogQuery({
    this.search = '',
    this.categoryId,
    this.kindId,
    this.page = 1,
  });

  bool get isFiltered => categoryId != null || kindId != null;

  CatalogQuery nextPage() => CatalogQuery(
    search: search,
    categoryId: categoryId,
    kindId: kindId,
    page: page + 1,
  );

  /// The same products from the first page.
  CatalogQuery firstPage() =>
      CatalogQuery(search: search, categoryId: categoryId, kindId: kindId);

  @override
  List<Object?> get props => [search, categoryId, kindId, page];
}

class CatalogPage extends Equatable {
  final List<CatalogProduct> products;
  final bool hasMore;

  const CatalogPage({required this.products, required this.hasMore});

  @override
  List<Object?> get props => [products, hasMore];
}

/// A product as the form sends it: a new one without [id].
class CatalogDraft extends Equatable {
  final int? id;
  final String name;
  final SaleUnit unit;

  /// Null for a product by weight, or not weighed yet.
  final int? weightGrams;

  /// Empty for a product without one.
  final String barcode;
  final int storeCategoryId;

  /// A photo just taken or picked; null keeps the one it has.
  final File? photo;

  /// The manager removed the photo.
  final bool withoutPhoto;

  const CatalogDraft({
    this.id,
    required this.name,
    required this.unit,
    this.weightGrams,
    this.barcode = '',
    required this.storeCategoryId,
    this.photo,
    this.withoutPhoto = false,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    weightGrams,
    barcode,
    storeCategoryId,
    photo?.path,
    withoutPhoto,
  ];
}
