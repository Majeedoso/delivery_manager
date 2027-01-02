import 'package:delivery_manager/core/utils/server_time.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';

class CatalogProductModel extends CatalogProduct {
  const CatalogProductModel({
    required super.id,
    required super.status,
    required super.name,
    super.brand,
    super.size,
    super.nameAr,
    required super.unit,
    super.weightGrams,
    super.barcode,
    super.imageUrl,
    super.storeCategoryId,
    super.source,
    super.verifiedAt,
  });

  factory CatalogProductModel.fromJson(Map<String, dynamic> json) =>
      CatalogProductModel(
        id: json['id'] as int,
        status: ProductStatus.of(json['status']),
        name: json['name'] as String,
        brand: json['brand'] as String?,
        size: json['size'] as String?,
        nameAr: json['name_ar'] as String?,
        unit: SaleUnit.of(json['unit']),
        weightGrams: json['weight_grams'] as int?,
        barcode: json['barcode'] as String?,
        imageUrl: json['image_url'] as String?,
        storeCategoryId: json['store_category_id'] as int?,
        source: json['source'] as String?,
        verifiedAt: tryParseServerTime(json['verified_at']),
      );

  /// A product as it was shown to the person who changes it: the server tells
  /// from it what someone else changed since. What it lacks is left out (a form
  /// would write "null").
  static Map<String, dynamic> seen(CatalogProduct product) => {
    'status': product.status.key,
    'name': product.name,
    'brand': ?product.brand,
    'size': ?product.size,
    'name_ar': ?product.nameAr,
    'unit': product.unit.name,
    'weight_grams': ?product.weightGrams,
    'barcode': ?product.barcode,
    'store_category_id': ?product.storeCategoryId,
    'image_url': ?product.imageUrl,
  };

  /// A product as the server writes it, for [fromJson] to read again.
  static Map<String, dynamic> toJson(CatalogProduct product) => {
    'id': product.id,
    ...seen(product),
    'source': ?product.source,
    'verified_at': ?product.verifiedAt?.toUtc().toIso8601String(),
  };
}

class CatalogPageModel extends CatalogPage {
  const CatalogPageModel({required super.products, required super.hasMore});

  factory CatalogPageModel.fromJson(Map<String, dynamic> json) =>
      CatalogPageModel(
        products: [
          for (final product in json['products'] as List)
            CatalogProductModel.fromJson(product as Map<String, dynamic>),
        ],
        hasMore: json['pagination']['has_more_pages'] as bool,
      );
}
