import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';

class KindModel extends Kind {
  const KindModel({
    required super.id,
    required super.nameAr,
    required super.nameFr,
    required super.nameEn,
    required super.isStore,
    required super.imageUrl,
    required super.isActive,
    required super.placesCount,
  });

  factory KindModel.fromJson(Map<String, dynamic> json) => KindModel(
    id: json['id'] as int,
    nameAr: json['name_ar'] as String,
    nameFr: json['name_fr'] as String,
    nameEn: json['name_en'] as String,
    isStore: json['store_type'] == 'store',
    imageUrl: json['image_url'] as String,
    isActive: json['is_active'] as bool,
    // (a phone that scans gets no count)
    placesCount: json['places_count'] as int? ?? 0,
  );
}
