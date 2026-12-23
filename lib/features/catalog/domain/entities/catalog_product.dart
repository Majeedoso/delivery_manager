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
  final String? barcode;
  final String? imageUrl;

  const CatalogProduct({
    required this.id,
    required this.name,
    required this.unit,
    this.barcode,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id, name, unit, barcode, imageUrl];
}

/// Which products are asked for: those whose name holds [search], or whose
/// barcode it is, 10 at a time.
class CatalogQuery extends Equatable {
  final String search;
  final int page;

  const CatalogQuery({this.search = '', this.page = 1});

  CatalogQuery nextPage() => CatalogQuery(search: search, page: page + 1);

  @override
  List<Object?> get props => [search, page];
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

  /// Empty for a product without one.
  final String barcode;

  /// A photo just taken or picked; null keeps the one it has.
  final File? photo;

  /// The manager removed the photo.
  final bool withoutPhoto;

  const CatalogDraft({
    this.id,
    required this.name,
    required this.unit,
    this.barcode = '',
    this.photo,
    this.withoutPhoto = false,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    unit,
    barcode,
    photo?.path,
    withoutPhoto,
  ];
}
