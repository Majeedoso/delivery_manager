import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_database.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_scan_remote_data_source.dart';
import 'package:delivery_manager/features/catalog_scan/data/repository/catalog_scan_repository_impl.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/platform.dart';

/// The catalog checked in the shops (the owner's plan, 2027-01-02), on a real
/// database: the copy of the catalog a phone scans without internet, the checks
/// it keeps until the server has them, each sent once and in order, and the
/// visits. Nothing a person did may be lost, whatever the network does.
void main() {
  const sync = '/catalog/sync';
  const checks = '/catalog/checks';
  const cola = '6134318001610';
  const semolina = '6130012345678';

  late FakeBackend backend;
  late CatalogDatabase database;
  late CatalogScanRepositoryImpl repository;
  var userId = 7;

  CatalogDatabase openDatabase() => CatalogDatabase(
    factory: databaseFactoryFfiNoIsolate,
    path: '${testTempFolder.path}/catalog.db',
  );

  CatalogScanRepositoryImpl repositoryOn(CatalogDatabase database) =>
      CatalogScanRepositoryImpl(
        database: database,
        remoteDataSource: CatalogScanRemoteDataSource(
          dio: testDio(backend),
          logger: silentLogger(),
        ),
        userId: () async => userId,
      );

  setUpAll(sqfliteFfiInit);

  setUp(() {
    userId = 7;
    backend = FakeBackend();
    database = openDatabase();
    repository = repositoryOn(database);
  });

  tearDown(() => database.close());

  /// The app closed, or killed, and opened again on the same phone.
  Future<void> restart() async {
    await database.close();
    database = openDatabase();
    repository = repositoryOn(database);
  }

  /// A phone that has downloaded these products.
  Future<void> havingDownloaded(List<Map<String, dynamic>> products) async {
    backend.reply('GET', sync, body: catalogSyncJson(products));
    await repository.pull().drain<void>();
  }

  final colaJson = catalogProductJson(
    id: 812,
    status: 'imported',
    name: 'Cola',
    brand: 'Amazone',
    unit: 'piece',
    barcode: cola,
    imageUrl: 'http://test.local/storage/catalog/off/$cola.jpg',
    storeCategoryId: null,
    source: 'openfoodfacts',
    verifiedAt: null,
  );

  File aPhoto([String name = 'cropped.jpg', List<int> bytes = const [1, 2]]) =>
      File('${testTempFolder.path}/$name')..writeAsBytesSync(bytes);

  /// The JSON of each check sent, in order.
  List<Map<String, dynamic>> sentChecks() => [
    for (final request in backend.requests)
      if (request.path == checks)
        jsonDecode(
              (request.data as FormData).fields
                  .singleWhere((field) => field.key == 'check')
                  .value,
            )
            as Map<String, dynamic>,
  ];

  void acceptsChecks({Map<String, dynamic>? product}) => backend.reply(
    'POST',
    checks,
    status: 201,
    body: ok({
      'check': catalogCheckJson(),
      'product': product ?? catalogProductJson(id: 812, barcode: cola),
    }),
  );

  Future<CatalogProduct> productOf(String barcode) async =>
      (await repository.scan(barcode)).product!;

  group('the download', () {
    test('keeps every page, then the categories and the kinds of shops of the '
        'last one', () async {
      backend.replyInTurn('GET', sync, [
        FakeReply(
          200,
          catalogSyncJson([
            colaJson,
          ], cursor: '2026-09-29 10:00:00|812', hasMore: true),
        ),
        FakeReply(
          200,
          catalogSyncJson([
            catalogProductJson(),
            catalogProductJson(id: 5, barcode: null),
          ], cursor: '2026-09-29 10:00:05|5'),
        ),
      ]);
      expect((await repository.open()).lastSync, isNull);

      expect(await repository.pull().toList(), [1, 3]);

      expect(backend.requests.first.query, isNot(contains('cursor')));
      expect(backend.requests.last.query['cursor'], '2026-09-29 10:00:00|812');
      final desk = await repository.open();
      expect(desk.lastSync, isNotNull);
      expect(desk.categories.single.nameFr, 'Farines et semoules');
      expect(desk.kinds.single.nameEn, 'Stores');
      expect((await productOf(semolina)).name, 'Semoule fine');
    });

    test('goes on from the last page it kept, once the network is back, and '
        'says it is not complete until then', () async {
      backend.replyInTurn('GET', sync, [
        FakeReply(
          200,
          catalogSyncJson(
            [colaJson],
            cursor: '2026-09-29 10:00:00|812',
            hasMore: true,
          ),
        ),
        const FakeReply.failure(DioExceptionType.connectionError),
      ]);

      await expectLater(
        repository.pull(),
        emitsInOrder([
          1,
          emitsError(
            isA<SyncException>().having(
              (error) => error.problem,
              'problem',
              SyncProblem.offline,
            ),
          ),
        ]),
      );
      expect((await repository.open()).lastSync, isNull);

      await restart();
      await havingDownloaded([catalogProductJson()]);

      expect(backend.requests.last.query['cursor'], '2026-09-29 10:00:00|812');
      expect((await productOf(cola)).name, 'Cola');
      expect((await repository.open()).lastSync, isNotNull);
    });

    test('later, brings what changed since and writes it over', () async {
      await havingDownloaded([colaJson]);

      backend.reply(
        'GET',
        sync,
        body: catalogSyncJson(
          [
            {...colaJson, 'name': 'Cola Amazone', 'barcode': '6134318001627'},
          ],
          cursor: '2026-09-30 08:00:00|812',
          categories: [
            storeCategoryJson(id: 3, nameEn: 'Drinks'),
          ],
        ),
      );
      await repository.pull().drain<void>();

      expect((await productOf('6134318001627')).name, 'Cola Amazone');
      expect((await repository.scan(cola)).product, isNull);
      expect((await repository.open()).categories.single.nameEn, 'Drinks');
    });

    test('nothing new leaves everything as it is', () async {
      await havingDownloaded([colaJson]);
      backend.reply('GET', sync, body: catalogSyncJson([]));

      expect(await repository.pull().toList(), [0]);

      expect((await productOf(cola)).name, 'Cola');
    });

    test('a server asked too often says how long to wait', () async {
      backend.reply(
        'GET',
        sync,
        status: 429,
        body: {'message': 'Too many requests.', 'retry_after': 42},
      );

      await expectLater(
        repository.pull(),
        emitsError(
          isA<SyncException>()
              .having((error) => error.problem, 'problem', SyncProblem.notNow)
              .having((error) => error.wait, 'wait', const Duration(seconds: 42)),
        ),
      );
    });
  });

  group('a scan', () {
    test('of a barcode nobody has written finds nothing', () async {
      await havingDownloaded([colaJson]);

      final found = await repository.scan('6130000000017');

      expect(found.product, isNull);
      expect(found.checkedAt, isNull);
    });

    test('answers at once in a catalog of 46,000 products', () async {
      await havingDownloaded([
        for (var id = 1; id <= 46000; id++)
          catalogProductJson(
            id: id,
            name: 'Produit $id',
            barcode: '${6130000000000 + id}',
          ),
      ]);

      final watch = Stopwatch()..start();
      final found = await repository.scan('6130000045999');
      expect(watch.elapsedMilliseconds, lessThan(100));

      expect(found.product!.name, 'Produit 45999');
    });
  });

  group('a check', () {
    setUp(() => havingDownloaded([colaJson, catalogProductJson()]));

    test('"It is right" is sent with the product as it was shown', () async {
      acceptsChecks();
      final product = await productOf(cola);

      await withClock(Clock.fixed(DateTime.utc(2027, 1, 10, 10, 12)), () async {
        await repository.keep(CatalogDraft.of(product));
        await repository.send().drain<void>();
      });

      expect(sentChecks().single, {
        'uuid': matches(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
        'product_id': 812,
        'barcode': cola,
        'result': 'confirmed',
        'seen': {
          'status': 'imported',
          'name': 'Cola',
          'brand': 'Amazone',
          'unit': 'piece',
          'barcode': cola,
          'image_url': 'http://test.local/storage/catalog/off/$cola.jpg',
        },
        'checked_at': '2027-01-10T10:12:00.000Z',
      });
    });

    test('a correction is sent with only what changed, a text emptied as '
        'none', () async {
      acceptsChecks();
      final product = await productOf(cola);

      await repository.keep(
        CatalogDraft(
          shown: product,
          name: 'Cola Amazone',
          size: '1 L',
          unit: SaleUnit.piece,
          weightGrams: 1000,
          barcode: cola,
          storeCategoryId: 1,
        ),
      );
      await repository.send().drain<void>();

      final sent = sentChecks().single;
      expect(sent['result'], 'corrected');
      expect(sent['fields'], {
        'name': 'Cola Amazone',
        'brand': null,
        'size': '1 L',
        'weight_grams': 1000,
        'store_category_id': 1,
      });
    });

    test('a missing product is sent with its barcode and all that is '
        'known of it', () async {
      acceptsChecks();

      await repository.keep(
        const CatalogDraft(
          name: 'Ifruit Orange',
          brand: 'Ifri',
          size: '33 cl',
          unit: SaleUnit.piece,
          weightGrams: 330,
          barcode: '6130000000017',
          storeCategoryId: 1,
        ),
      );
      await repository.send().drain<void>();

      final sent = sentChecks().single;
      expect(sent, isNot(contains('product_id')));
      expect(sent, isNot(contains('seen')));
      expect(sent['barcode'], '6130000000017');
      expect(sent['result'], 'added');
      expect(sent['fields'], {
        'name': 'Ifruit Orange',
        'brand': 'Ifri',
        'size': '33 cl',
        'unit': 'piece',
        'weight_grams': 330,
        'barcode': '6130000000017',
        'store_category_id': 1,
      });
    });

    test('"Finish later" needs no name, "no longer sold" says why', () async {
      acceptsChecks();

      await repository.keep(
        const CatalogDraft(
          status: ProductStatus.toFinish,
          name: '',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
        ),
      );
      await repository.keep(
        CatalogDraft.of(
          await productOf(cola),
          status: ProductStatus.removed,
          removal: ProductRemoval.notSold,
        ),
      );
      await repository.send().drain<void>();

      final [later, removed] = sentChecks();
      expect(later['result'], 'to_finish');
      expect(later['fields'], {'unit': 'piece', 'barcode': '6130000000017'});
      expect(removed['result'], 'removed');
      expect(removed['removal'], 'not_sold');
      expect(removed, isNot(contains('fields')));
    });

    test('is what the next scan shows, before the catalog, until the server '
        'has it', () async {
      final product = await productOf(cola);
      await withClock(Clock.fixed(DateTime(2027, 1, 10, 10, 12)), () async {
        await repository.keep(
          CatalogDraft(
            shown: product,
            name: 'Cola Amazone',
            unit: SaleUnit.piece,
            barcode: cola,
          ),
        );

        final mine = await repository.scan(cola);
        expect(mine.product!.id, 812);
        expect(mine.product!.name, 'Cola Amazone');
        expect(mine.product!.brand, isNull);
        expect(mine.product!.status, ProductStatus.verified);
        expect(mine.product!.verifiedAt, DateTime(2027, 1, 10, 10, 12));
        expect(mine.checkedAt, DateTime(2027, 1, 10, 10, 12));

        acceptsChecks(
          product: catalogProductJson(
            id: 812,
            barcode: cola,
            name: 'Cola Amazone 2',
          ),
        );
        await repository.send().drain<void>();

        final sent = await repository.scan(cola);
        expect(sent.product!.name, 'Cola Amazone 2');
        expect(sent.checkedAt, DateTime(2027, 1, 10, 10, 12));
      });
    });

    test('on a product added here and not sent yet goes after the one that '
        'added it, without an id', () async {
      acceptsChecks();
      const draft = CatalogDraft(
        name: 'Ifruit',
        unit: SaleUnit.piece,
        barcode: '6130000000017',
      );
      await repository.keep(draft);
      final added = await productOf('6130000000017');

      await repository.keep(
        CatalogDraft(
          shown: added,
          name: 'Ifruit Orange',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
        ),
      );
      await repository.send().drain<void>();

      final [first, second] = sentChecks();
      expect(first['result'], 'added');
      expect(second['result'], 'corrected');
      expect(second, isNot(contains('product_id')));
      expect(second['barcode'], '6130000000017');
      expect(second['fields'], {'name': 'Ifruit Orange'});
    });

    test('that added a product is remembered once it is sent, under the number '
        'the catalog gave it', () async {
      const ifruit = '6130000000017';
      await repository.keep(
        const CatalogDraft(name: 'Ifruit', unit: SaleUnit.piece, barcode: ifruit),
      );
      // Its barcode was wrong
      await repository.keep(
        CatalogDraft(
          shown: await productOf(ifruit),
          name: 'Ifruit',
          unit: SaleUnit.piece,
          barcode: '6130000000024',
        ),
      );
      backend.replyInTurn('POST', checks, [
        FakeReply(
          201,
          ok({
            'check': catalogCheckJson(),
            'product': catalogProductJson(id: 50000, barcode: ifruit),
          }),
        ),
        const FakeReply.failure(DioExceptionType.connectionError),
        FakeReply(
          201,
          ok({
            'check': catalogCheckJson(),
            'product': catalogProductJson(id: 50000, barcode: '6130000000024'),
          }),
        ),
      ]);

      await expectLater(
        repository.send().drain<void>(),
        throwsA(isA<SyncException>()),
      );
      expect((await repository.scan(ifruit)).product, isNull);

      await repository.send().drain<void>();
      final found = await repository.scan('6130000000024');
      expect(found.product!.id, 50000);
      expect(found.checkedAt, isNotNull);
    });

    test('that added a product still waiting for a manager says it was '
        'checked', () async {
      await repository.keep(
        const CatalogDraft(
          name: 'Ifruit',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
        ),
      );
      backend.reply(
        'POST',
        checks,
        status: 202,
        body: ok({
          'check': catalogCheckJson(state: 'waiting'),
          'product': null,
        }),
      );
      await repository.send().drain<void>();

      final found = await repository.scan('6130000000017');
      expect(found.product!.name, 'Ifruit');
      expect(found.checkedAt, isNotNull);
    });

    test('that gives a product its new barcode leaves the old one unknown, as '
        'the server will', () async {
      final product = await productOf(cola);
      await repository.keep(
        CatalogDraft(
          shown: product,
          name: 'Cola',
          brand: 'Amazone',
          unit: SaleUnit.piece,
          barcode: '6134318001627',
        ),
      );

      expect((await productOf('6134318001627')).id, 812);
      expect((await repository.scan(cola)).product, isNull);
    });

    test('of someone else on this phone is neither shown nor sent', () async {
      await repository.keep(
        CatalogDraft(
          shown: await productOf(cola),
          name: 'Mine',
          unit: SaleUnit.piece,
          barcode: cola,
        ),
      );

      userId = 8;
      expect((await productOf(cola)).name, 'Cola');
      expect((await repository.outbox()).waiting, 0);
      await repository.send().drain<void>();
      expect(sentChecks(), isEmpty);

      userId = 7;
      expect((await repository.outbox()).waiting, 1);
    });
  });

  group('a photo', () {
    setUp(() => havingDownloaded([colaJson]));

    test('is copied out of the cache, shown, sent with its check, then '
        'forgotten', () async {
      acceptsChecks();
      final taken = aPhoto();
      await repository.keep(
        CatalogDraft(
          shown: await productOf(cola),
          name: 'Cola',
          brand: 'Amazone',
          unit: SaleUnit.piece,
          barcode: cola,
          photo: taken,
        ),
      );
      // Android empties the cache when it likes
      taken.deleteSync();

      final kept = (await repository.scan(cola)).photo!;
      expect(kept.readAsBytesSync(), [1, 2]);

      await repository.send().drain<void>();

      final form = backend.last('POST', checks).data as FormData;
      expect(form.files.single.key, 'photo');
      expect(form.files.single.value.filename, endsWith('.jpg'));
      // Nothing but the photo changed: the product was right
      expect(sentChecks().single['result'], 'confirmed');
      expect(kept.existsSync(), isFalse);
    });

    test('stays in sight when the product is corrected again before it is '
        'sent', () async {
      await repository.keep(
        CatalogDraft(
          shown: await productOf(cola),
          name: 'Cola',
          brand: 'Amazone',
          unit: SaleUnit.piece,
          barcode: cola,
          photo: aPhoto(),
        ),
      );
      await repository.keep(
        CatalogDraft(
          shown: await productOf(cola),
          name: 'Cola Amazone',
          unit: SaleUnit.piece,
          barcode: cola,
        ),
      );

      final found = await repository.scan(cola);
      expect(found.product!.name, 'Cola Amazone');
      expect(found.photo!.readAsBytesSync(), [1, 2]);
    });

    test('still to be taken keeps its check on the phone: sent once the camera '
        'has answered', () async {
      acceptsChecks();
      final uuid = await repository.keep(
        CatalogDraft.of(await productOf(cola)),
        awaitsPhoto: true,
      );
      await repository.send().drain<void>();
      expect(sentChecks(), isEmpty);
      expect((await repository.outbox()).waiting, 1);

      await repository.addPhoto(uuid, aPhoto());
      await repository.send().drain<void>();

      expect((backend.last('POST', checks).data as FormData).files, hasLength(1));
      expect((await repository.outbox()).waiting, 0);
    });

    test('that is not taken after all sends the check without one', () async {
      acceptsChecks();
      final uuid = await repository.keep(
        CatalogDraft.of(await productOf(cola)),
        awaitsPhoto: true,
      );

      await repository.addPhoto(uuid, null);
      await repository.send().drain<void>();

      expect((backend.last('POST', checks).data as FormData).files, isEmpty);
    });

    test('lost with the app, killed while the camera was open, does not take '
        'the check with it', () async {
      acceptsChecks();
      await repository.keep(
        CatalogDraft.of(await productOf(cola)),
        awaitsPhoto: true,
      );

      await restart();
      await repository.send().drain<void>();

      expect(sentChecks().single['result'], 'confirmed');
    });

    test('no check names is cleared at the next start', () async {
      await repository.keep(
        CatalogDraft(
          name: 'Ifruit',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
          photo: aPhoto(),
        ),
      );
      final kept = (await repository.scan('6130000000017')).photo!;
      final orphan = File('${kept.parent.path}/orphan.jpg')
        ..writeAsBytesSync([3]);

      await restart();

      expect((await repository.scan('6130000000017')).photo, isNotNull);
      expect(orphan.existsSync(), isFalse);
      expect(kept.existsSync(), isTrue);
    });
  });

  group('the sending', () {
    setUp(() => havingDownloaded([colaJson, catalogProductJson()]));

    /// Adds [count] products, a minute apart.
    Future<void> adding(int count) async {
      for (var i = 1; i <= count; i++) {
        await repository.keep(
          CatalogDraft(
            name: 'Produit $i',
            unit: SaleUnit.piece,
            barcode: '613000000000$i',
          ),
        );
      }
    }

    List<Object?> sentNames() => [
      for (final check in sentChecks()) (check['fields'] as Map)['name'],
    ];

    test('goes the oldest first and says each step', () async {
      acceptsChecks();
      await adding(3);

      expect(await repository.send().length, 3);

      expect(sentNames(), ['Produit 1', 'Produit 2', 'Produit 3']);
      expect((await repository.outbox()).waiting, 0);
    });

    test('stops when the network is lost, and goes on later with what is '
        'left', () async {
      await adding(3);
      final sent = FakeReply(201, ok({'check': catalogCheckJson()}));
      backend.replyInTurn('POST', checks, [
        sent,
        const FakeReply.failure(DioExceptionType.connectionError),
        sent,
      ]);

      await expectLater(
        repository.send().drain<void>(),
        throwsA(
          isA<SyncException>().having(
            (error) => error.problem,
            'problem',
            SyncProblem.offline,
          ),
        ),
      );
      expect((await repository.outbox()).waiting, 2);

      await restart();
      await repository.send().drain<void>();

      expect(sentNames(), ['Produit 1', 'Produit 2', 'Produit 2', 'Produit 3']);
      expect((await repository.outbox()).waiting, 0);
    });

    test('sends the same check again, by the same id, when the answer was '
        'lost on the way', () async {
      await adding(1);
      backend.replyInTurn('POST', checks, [
        const FakeReply.failure(DioExceptionType.receiveTimeout),
        FakeReply(
          200,
          ok({'check': catalogCheckJson()}, message: 'Already received'),
        ),
      ]);

      await expectLater(
        repository.send().drain<void>(),
        throwsA(isA<SyncException>()),
      );
      await repository.send().drain<void>();

      final [first, second] = sentChecks();
      expect(second['uuid'], first['uuid']);
      expect((await repository.outbox()).waiting, 0);
    });

    test('puts a refused check aside with its reason, and goes on', () async {
      await adding(2);
      backend.replyInTurn('POST', checks, [
        FakeReply(
          422,
          validationError({
            'fields.store_category_id': ['This category no longer exists'],
          }),
        ),
        FakeReply(201, ok({'check': catalogCheckJson()})),
      ]);

      await repository.send().drain<void>();

      var outbox = await repository.outbox();
      expect(outbox.waiting, 0);
      final refused = outbox.refused.single;
      expect(refused.label, 'Produit 1');
      expect(refused.barcode, '6130000000001');
      expect(refused.reason, 'This category no longer exists');
      // The catalog does not have it
      expect((await repository.scan('6130000000001')).product, isNull);

      // Tried again, then given up
      await repository.retryRefused();
      outbox = await repository.outbox();
      expect(outbox.waiting, 1);
      expect(outbox.refused, isEmpty);

      backend.reply('POST', checks, status: 422, body: validationError({}));
      await repository.send().drain<void>();
      await repository.forget((await repository.outbox()).refused.single.uuid);
      outbox = await repository.outbox();
      expect((outbox.waiting, outbox.refused.length), (0, 0));
    });

    test('kept for a decision is settled for the phone, and counted', () async {
      await adding(1);
      backend.reply(
        'POST',
        checks,
        status: 202,
        body: ok({
          'check': catalogCheckJson(state: 'waiting', reason: 'conflict'),
          'product': null,
        }),
      );

      await repository.send().drain<void>();

      final outbox = await repository.outbox();
      expect(outbox.waiting, 0);
      expect(outbox.inReview, 1);
    });

    test('stops when the session has ended, and keeps everything', () async {
      await adding(2);
      backend.reply(
        'POST',
        checks,
        status: 401,
        body: {'message': 'Unauthenticated.'},
      );

      await expectLater(
        repository.send().drain<void>(),
        throwsA(
          isA<SyncException>().having(
            (error) => error.problem,
            'problem',
            SyncProblem.signedOut,
          ),
        ),
      );

      expect(backend.count('POST', checks), 1);
      expect((await repository.outbox()).waiting, 2);
    });

    test('waits as long as a server asked too often says', () async {
      await adding(2);
      backend.reply(
        'POST',
        checks,
        status: 429,
        body: {'message': 'Too many requests.', 'retry_after': 30},
      );

      await expectLater(
        repository.send().drain<void>(),
        throwsA(
          isA<SyncException>().having(
            (error) => error.wait,
            'wait',
            const Duration(seconds: 30),
          ),
        ),
      );

      expect(backend.count('POST', checks), 1);
      expect((await repository.outbox()).waiting, 2);
    });

    test('a check the server fails on does not hold back the others', () async {
      await adding(3);
      backend.replyInTurn('POST', checks, [
        FakeReply(500, failure('Server Error')),
        FakeReply(201, ok({'check': catalogCheckJson()})),
      ]);

      await repository.send().drain<void>();

      expect(sentNames(), ['Produit 1', 'Produit 2', 'Produit 3']);
      expect((await repository.outbox()).waiting, 1);
      expect((await repository.outbox()).refused, isEmpty);
    });

    test('a server that is down is not asked for each check', () async {
      await adding(5);
      backend.reply('POST', checks, status: 503, body: '<html>Down</html>');

      await expectLater(
        repository.send().drain<void>(),
        throwsA(
          isA<SyncException>().having(
            (error) => error.problem,
            'problem',
            SyncProblem.notNow,
          ),
        ),
      );

      expect(backend.count('POST', checks), 2);
      expect((await repository.outbox()).waiting, 5);
    });
  });

  group('a visit', () {
    const uuid = '5f0c0f1e-0f54-4d8a-9c26-7e3b2a1d9c10';
    final started = DateTime(2027, 1, 10, 9);
    final visit = ShopVisit(
      uuid: uuid,
      place: 'Superette Nour',
      city: 'Blida',
      startedAt: started,
    );

    setUp(() => havingDownloaded([colaJson, catalogProductJson()]));

    test('going on is found again after a restart, with what was done in '
        'it', () async {
      await repository.saveVisit(visit);
      await repository.scan(cola);
      await repository.scan(semolina);
      await repository.scan(semolina);
      await repository.keep(CatalogDraft.of(await productOf(semolina)));
      await repository.keep(
        CatalogDraft(
          name: 'Ifruit',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
          photo: aPhoto(),
        ),
      );

      await restart();
      final desk = await repository.open();

      expect(desk.visit!.place, 'Superette Nour');
      expect(desk.visit!.city, 'Blida');
      expect(desk.visit!.startedAt, started);
      expect(desk.visit!.scanned, 4);
      expect(desk.summary!.results, {
        CheckResult.confirmed: 1,
        CheckResult.added: 1,
      });
      expect(desk.summary!.checked, 2);
      expect(desk.summary!.photos, 1);
      expect(desk.summary!.waiting, 2);
    });

    test('is sent before its checks, and again once it ends', () async {
      backend.reply('PUT', '/catalog/visits/$uuid', body: ok({}));
      acceptsChecks();
      await repository.saveVisit(visit);
      await repository.scan(cola);
      await repository.keep(CatalogDraft.of(await productOf(cola)));

      await repository.send().drain<void>();

      expect([for (final request in backend.requests.skip(1)) '$request'], [
        'PUT /catalog/visits/$uuid',
        'POST $checks',
      ]);
      expect(backend.last('PUT', '/catalog/visits/$uuid').json, {
        'place': 'Superette Nour',
        'city': 'Blida',
        'address': '',
        'note': '',
        'scanned': 2,
        'started_at': started.toUtc().toIso8601String(),
        'finished_at': null,
      });
      expect(sentChecks().single['visit_uuid'], uuid);

      // Nothing changed: not sent again
      await repository.send().drain<void>();
      expect(backend.count('PUT', '/catalog/visits/$uuid'), 1);

      final ended = started.add(const Duration(hours: 2));
      await repository.saveVisit(visit.copyWith(finishedAt: ended));
      await repository.send().drain<void>();

      expect(backend.count('PUT', '/catalog/visits/$uuid'), 2);
      expect(
        backend.last('PUT', '/catalog/visits/$uuid').json['finished_at'],
        ended.toUtc().toIso8601String(),
      );
      // Over: the next checks are in none
      expect((await repository.open()).visit, isNull);
      await repository.keep(CatalogDraft.of(await productOf(semolina)));
      await repository.send().drain<void>();
      expect(sentChecks().last, isNot(contains('visit_uuid')));
    });

    test('the server does not take does not hold back the checks', () async {
      backend.reply(
        'PUT',
        '/catalog/visits/$uuid',
        status: 404,
        body: failure('This visit no longer exists'),
      );
      acceptsChecks();
      await repository.saveVisit(visit);
      await repository.keep(CatalogDraft.of(await productOf(cola)));

      await repository.send().drain<void>();
      await repository.send().drain<void>();

      expect(sentChecks(), hasLength(1));
      expect(backend.count('PUT', '/catalog/visits/$uuid'), 1);
    });
  });

  group('the phone', () {
    setUp(() => havingDownloaded([colaJson, catalogProductJson()]));

    test('remembers what was checked until the visit is over, and a day at '
        'least', () async {
      acceptsChecks(product: colaJson);
      backend.reply('PUT', '/catalog/visits/a', body: ok({}));
      final monday = DateTime(2027, 1, 4, 10);
      Future<DateTime?> checkedAt(String barcode) async =>
          (await repository.scan(barcode)).checkedAt;

      await withClock(Clock.fixed(monday), () async {
        await repository.keep(CatalogDraft.of(await productOf(cola)));
        final visit = ShopVisit(uuid: 'a', place: 'Nour', startedAt: monday);
        await repository.saveVisit(visit);
        await repository.keep(CatalogDraft.of(await productOf(semolina)));
        await repository.send().drain<void>();
        await restart();
        expect(await checkedAt(cola), monday);
        expect(await checkedAt(semolina), monday);
      });

      await withClock(Clock.fixed(DateTime(2027, 1, 6, 10)), () async {
        await restart();
        expect(await checkedAt(cola), isNull);
        // Its visit still goes on
        expect(await checkedAt(semolina), monday);
        expect((await repository.open()).summary!.checked, 1);
      });
    });

    test('never forgets one that is not sent', () async {
      await withClock(Clock.fixed(DateTime(2027, 1, 4)), () async {
        await repository.keep(CatalogDraft.of(await productOf(cola)));
      });

      await withClock(Clock.fixed(DateTime(2027, 3, 4)), () async {
        await restart();
        expect((await repository.outbox()).waiting, 1);
      });
    });

    test('says which product has the same name, brand and size under another '
        'barcode', () async {
      const another = CatalogDraft(
        name: 'COLA amazone',
        unit: SaleUnit.piece,
        barcode: '6134318001627',
      );

      expect((await repository.twinOf(another))!.id, 812);
      // One added a minute ago too
      await repository.keep(
        const CatalogDraft(
          name: 'Ifruit',
          unit: SaleUnit.piece,
          barcode: '6130000000017',
        ),
      );
      const samePackage = CatalogDraft(
        name: 'ifruit',
        unit: SaleUnit.piece,
        barcode: '6130000000024',
      );
      expect((await repository.twinOf(samePackage))!.name, 'Ifruit');
      expect(
        await repository.twinOf(
          const CatalogDraft(
            name: 'Cola',
            brand: 'Amazone',
            size: '2 L',
            unit: SaleUnit.piece,
            barcode: '6134318001627',
          ),
        ),
        isNull,
      );
    });

    test('does not offer one that was taken off the catalog as the same '
        'product', () async {
      backend.reply(
        'GET',
        sync,
        body: catalogSyncJson([
          {...colaJson, 'status': 'removed'},
        ]),
      );
      await repository.pull().drain<void>();

      expect(
        await repository.twinOf(
          const CatalogDraft(
            name: 'Cola Amazone',
            unit: SaleUnit.piece,
            barcode: '6134318001627',
          ),
        ),
        isNull,
      );
    });
  });
}
