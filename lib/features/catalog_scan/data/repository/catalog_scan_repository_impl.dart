import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_database.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_scan_remote_data_source.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';

class CatalogScanRepositoryImpl implements BaseCatalogScanRepository {
  final CatalogDatabase database;
  final CatalogScanRemoteDataSource remoteDataSource;

  /// The account the checks belong to: several people may share a phone.
  final Future<int?> Function() userId;

  CatalogScanRepositoryImpl({
    required this.database,
    required this.remoteDataSource,
    required this.userId,
  });

  Future<int> get _user async => await userId() ?? 0;

  @override
  Future<ScanDesk> open() async {
    final meta = await database.meta();
    List<Map<String, dynamic>> list(String key) =>
        (jsonDecode(meta[key] ?? '[]') as List).cast();
    final visit = await database.visitOf(await _user);
    return ScanDesk(
      lastSync: DateTime.tryParse(meta['synced_at'] ?? '')?.toLocal(),
      categories: list('categories').map(StoreCategoryModel.fromJson).toList(),
      kinds: list('kinds').map(KindModel.fromJson).toList(),
      visit: visit,
      summary: visit == null ? null : await database.summaryOf(visit.uuid),
    );
  }

  @override
  Future<FoundProduct> scan(String barcode) async {
    final user = await _user;
    await database.countScan(user);
    return database.find(user, barcode);
  }

  @override
  Future<CatalogProduct?> twinOf(CatalogDraft draft) async =>
      database.twinOf(await _user, draft);

  @override
  Future<String> keep(CatalogDraft draft, {bool awaitsPhoto = false}) async =>
      database.keep(await _user, draft, awaitsPhoto: awaitsPhoto);

  @override
  Future<void> addPhoto(String uuid, File? photo) =>
      database.addPhoto(uuid, photo);

  @override
  Future<void> saveVisit(ShopVisit visit) async =>
      database.saveVisit(await _user, visit);

  @override
  Future<Outbox> outbox() async => database.outboxOf(await _user);

  @override
  Future<void> retryRefused() async => database.retryRefused(await _user);

  @override
  Future<void> forget(String uuid) => database.forget(uuid);

  @override
  Stream<void> send() async* {
    final user = await _user;
    var hasFailed = false;

    /// One the server cannot answer is left for the next time; a second in a
    /// row means that it is down.
    Future<void> attempt(
      Future<void> Function() request, {
      required Future<void> Function(String reason) onRefused,
    }) async {
      try {
        await request();
      } on SyncException catch (error) {
        switch (error) {
          case SyncException(problem: SyncProblem.refused):
            await onRefused(error.message);
          case SyncException(problem: SyncProblem.notNow, wait: null)
              when !hasFailed:
            hasFailed = true;
            return;
          default:
            rethrow;
        }
      }
      hasFailed = false;
    }

    for (final (:visit, :version) in await database.visitsToSend(user)) {
      Future<void> settled([_]) => database.visitSent(visit.uuid, version);
      await attempt(() async {
        await remoteDataSource.saveVisit(visit);
        await settled();
      }, onRefused: settled);
    }

    Future<QueuedCheck?> after(int id) => database.nextCheck(user, after: id);
    for (
      var check = await after(0);
      check != null;
      check = await after(check.id)
    ) {
      final sent = check;
      await attempt(() async {
        final answer = await remoteDataSource.sendCheck(sent.body, sent.photo);
        await database.checkSent(
          sent,
          isInReview: answer.isInReview,
          product: answer.product,
        );
      }, onRefused: (reason) => database.checkRefused(sent, reason));
      yield null;
    }
  }

  @override
  Stream<int> pull() async* {
    var read = 0;
    var hasMore = true;
    while (hasMore) {
      final page = await remoteDataSource.sync(
        (await database.meta())['cursor'],
      );
      hasMore = page.hasMore;
      await database.saveProducts(page.products, {
        'cursor': ?page.cursor,
        if (!hasMore) ...{
          'synced_at': clock.now().toUtc().toIso8601String(),
          'categories': jsonEncode(page.categories),
          'kinds': jsonEncode(page.kinds),
        },
      });
      yield read += page.products.length;
    }
  }
}
