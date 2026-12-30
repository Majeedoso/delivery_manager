import 'package:equatable/equatable.dart';

/// A category of the shops' products, in the three languages. Every shop can
/// use it; the kinds of shops it names only shorten the list it is chosen from.
class StoreCategory extends Equatable {
  final int id;
  final String nameAr;
  final String nameFr;
  final String nameEn;

  /// The kinds of shops that use it; empty for all of them.
  final List<int> kindIds;

  /// The catalog's products in it.
  final int productsCount;

  const StoreCategory({
    required this.id,
    required this.nameAr,
    required this.nameFr,
    required this.nameEn,
    this.kindIds = const [],
    this.productsCount = 0,
  });

  String nameIn(String languageCode) => switch (languageCode) {
    'ar' => nameAr,
    'fr' => nameFr,
    _ => nameEn,
  };

  /// This kind of shops uses it; null is every kind.
  bool isOf(int? kindId) =>
      kindId == null || kindIds.isEmpty || kindIds.contains(kindId);

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameFr,
    nameEn,
    kindIds,
    productsCount,
  ];
}

/// A category as the form sends it: a new one without [id].
class StoreCategoryDraft extends Equatable {
  final int? id;
  final String nameAr;
  final String nameFr;
  final String nameEn;
  final List<int> kindIds;

  const StoreCategoryDraft({
    this.id,
    required this.nameAr,
    required this.nameFr,
    required this.nameEn,
    this.kindIds = const [],
  });

  @override
  List<Object?> get props => [id, nameAr, nameFr, nameEn, kindIds];
}
