import 'package:delivery_manager/core/utils/server_time.dart';
import 'package:delivery_manager/features/catalog/data/models/catalog_product_model.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';

/// A check as the server writes it.
CatalogCheck checkFromJson(Map<String, dynamic> json) {
  final visit = json['visit'] as Map<String, dynamic>?;
  final now = json['product'];
  return CatalogCheck(
    id: json['id'] as int,
    result: CheckResult.of(json['result']),
    state: CheckState.of(json['state']),
    isOpposed: json['reason'] == 'conflict',
    barcode: json['barcode'] as String?,
    before: json['before'] as Map<String, dynamic>,
    after: json['after'] as Map<String, dynamic>,
    taken: (json['taken'] as List?)?.cast<String>(),
    note: json['note'] as String?,
    by: json['by'] as String?,
    checkedAt: parseServerTime(json['checked_at'] as String),
    shop: visit == null
        ? null
        : shopName(visit['place'] as String, visit['city'] as String?),
    decidedBy: json['decided_by'] as String?,
    decidedAt: tryParseServerTime(json['decided_at']),
    decisionNote: json['decision_note'] as String?,
    product: now == null
        ? null
        : CatalogProductModel.fromJson(now as Map<String, dynamic>),
  );
}

PastVisit visitFromJson(Map<String, dynamic> json) => PastVisit(
  visit: ShopVisit(
    uuid: json['uuid'] as String,
    place: json['place'] as String,
    city: json['city'] as String? ?? '',
    address: json['address'] as String? ?? '',
    note: json['note'] as String? ?? '',
    scanned: json['scanned'] as int,
    startedAt: parseServerTime(json['started_at'] as String),
    finishedAt: tryParseServerTime(json['finished_at']),
  ),
  summary: VisitSummary(results: _results(json['results'] as Map)),
  by: json['by'] as String?,
);

CatalogProgress progressFromJson(Map<String, dynamic> json) {
  final missing = json['missing'] as Map;
  return CatalogProgress(
    statuses: _statuses(json['statuses'] as Map),
    sources: [
      for (final part in json['sources'] as List)
        ProgressPart(
          source: part['source'] as String?,
          statuses: _statuses(part as Map),
        ),
    ],
    categories: [
      for (final part in json['categories'] as List)
        ProgressPart(
          id: part['id'] as int?,
          name: part['name'] as String?,
          statuses: _statuses(part as Map),
        ),
    ],
    lacking: {
      for (final lack in ProductLack.values)
        lack: missing[lack.name] as int? ?? 0,
    },
    withoutCategory: missing['category'] as int? ?? 0,
    results: _results(json['results'] as Map),
    waiting: json['waiting'] as int,
    places: [
      for (final shop in json['places'] as List)
        CheckedShop(
          place: shop['place'] as String,
          city: shop['city'] as String?,
          checks: shop['checks'] as int,
        ),
    ],
  );
}

Map<ProductStatus, int> _statuses(Map counts) => {
  for (final status in ProductStatus.values)
    status: counts[status.key] as int? ?? 0,
};

Map<CheckResult, int> _results(Map counts) => {
  for (final result in CheckResult.values)
    result: counts[result.key] as int? ?? 0,
};
