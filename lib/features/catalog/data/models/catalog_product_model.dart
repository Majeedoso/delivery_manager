import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';

class CatalogProductModel extends CatalogProduct {
  const CatalogProductModel({
    required super.id,
    required super.name,
    required super.unit,
    super.weightGrams,
    super.barcode,
    super.imageUrl,
    super.storeCategoryId,
  });

  factory CatalogProductModel.fromJson(Map<String, dynamic> json) =>
      CatalogProductModel(
        id: json['id'] as int,
        name: json['name'] as String,
        unit: SaleUnit.of(json['unit']),
        weightGrams: json['weight_grams'] as int?,
        barcode: json['barcode'] as String?,
        imageUrl: json['image_url'] as String?,
        storeCategoryId: json['store_category_id'] as int?,
      );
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
