import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';

class StoreCategoryModel extends StoreCategory {
  const StoreCategoryModel({
    required super.id,
    required super.nameAr,
    required super.nameFr,
    required super.nameEn,
    required super.kindIds,
    required super.productsCount,
  });

  factory StoreCategoryModel.fromJson(Map<String, dynamic> json) =>
      StoreCategoryModel(
        id: json['id'] as int,
        nameAr: json['name_ar'] as String,
        nameFr: json['name_fr'] as String,
        nameEn: json['name_en'] as String,
        kindIds: (json['kind_ids'] as List).cast<int>(),
        productsCount: json['products_count'] as int,
      );
}
