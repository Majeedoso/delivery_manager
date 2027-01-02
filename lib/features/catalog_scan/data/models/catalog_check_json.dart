import 'package:delivery_manager/features/catalog/data/models/catalog_product_model.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';

/// What a check changes in the product it was shown, by the server's names:
/// all it says of a new one. A text emptied is none.
Map<String, dynamic> _changesOf(CatalogDraft draft) {
  final before = switch (draft.shown) {
    null => const <String, dynamic>{},
    final shown => CatalogProductModel.seen(shown),
  };
  final after = {
    'name': draft.name,
    'brand': draft.brand,
    'size': draft.size,
    'name_ar': draft.nameAr,
    'unit': draft.unit.name,
    'weight_grams': draft.weightGrams,
    'barcode': draft.barcode,
    'store_category_id': draft.storeCategoryId,
  };
  return {
    for (final MapEntry(key: field, :value) in after.entries)
      if ((value ?? '') != (before[field] ?? ''))
        field: value == '' ? null : value,
  };
}

/// What was said of the product.
CheckResult resultOf(CatalogDraft draft) => switch (draft.status) {
  ProductStatus.removed => CheckResult.removed,
  ProductStatus.toFinish => CheckResult.toFinish,
  _ when draft.shown == null => CheckResult.added,
  _ when _changesOf(draft).isEmpty => CheckResult.confirmed,
  _ => CheckResult.corrected,
};

/// A check as `POST /catalog/checks` reads it: the product as it was shown,
/// what changes in it, and the id that keeps it from being written twice.
Map<String, dynamic> checkJson(
  CatalogDraft draft, {
  required String uuid,
  required DateTime checkedAt,
  String? visitUuid,
}) {
  final shown = draft.shown;
  final changes = _changesOf(draft);
  return {
    'uuid': uuid,
    // (one added here has none yet: the server finds it by its barcode)
    if (shown != null && shown.id > 0) 'product_id': shown.id,
    'barcode': ?(shown == null ? changes['barcode'] : shown.barcode),
    'result': resultOf(draft).key,
    'removal': ?draft.removal?.key,
    if (shown != null) 'seen': CatalogProductModel.seen(shown),
    if (changes.isNotEmpty) 'fields': changes,
    'visit_uuid': ?visitUuid,
    'checked_at': checkedAt.toUtc().toIso8601String(),
  };
}

/// The product as a check leaves it, until the server says it.
CatalogProduct checkedProduct(CatalogDraft draft, DateTime checkedAt) {
  final shown = draft.shown;
  String? orNone(String text) => text.isEmpty ? null : text;
  return CatalogProduct(
    id: shown?.id ?? 0,
    status: draft.status,
    name: draft.name,
    brand: orNone(draft.brand),
    size: orNone(draft.size),
    nameAr: orNone(draft.nameAr),
    unit: draft.unit,
    weightGrams: draft.weightGrams,
    barcode: orNone(draft.barcode),
    imageUrl: shown?.imageUrl,
    storeCategoryId: draft.storeCategoryId,
    source: shown?.source,
    verifiedAt: draft.status == ProductStatus.verified
        ? checkedAt
        : shown?.verifiedAt,
  );
}
