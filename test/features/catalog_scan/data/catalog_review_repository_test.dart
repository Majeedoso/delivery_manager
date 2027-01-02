import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/data/datasource/catalog_review_remote_data_source.dart';
import 'package:delivery_manager/features/catalog_scan/data/repository/catalog_review_repository_impl.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';

/// What the office reads of the checks made in the shops (the owner's plan,
/// 2027-01-02): their list, a decision on one that waits, the visits and how
/// far the work is.
void main() {
  late FakeBackend backend;
  late BaseCatalogReviewRepository repository;

  setUp(() {
    backend = FakeBackend();
    repository = CatalogReviewRepositoryImpl(
      CatalogReviewRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      ),
    );
  });

  T read<T>(Either<Failure, T> answer) =>
      answer.fold((failure) => fail(failure.message), (value) => value);

  Failure refused<T>(Either<Failure, T> answer) =>
      answer.fold((failure) => failure, (_) => fail('it was not refused'));

  group('the checks', () {
    const path = '/catalog/checks';

    test('say who found what, where, when, and what became of it', () async {
      backend.reply(
        'GET',
        path,
        body: catalogRowsJson('checks', [
          catalogCheckJson(
            state: 'waiting',
            reason: 'conflict',
            before: {'name': 'Semoule fine', 'weight_grams': null},
            after: {'name': 'Semoule extra fine', 'weight_grams': 1000},
            note: 'Nouveau paquet',
            visit: {'uuid': 'v-1', 'place': 'Superette Nour', 'city': 'Blida'},
            product: catalogProductJson(name: 'Semoule'),
          ),
          catalogCheckJson(
            id: 30,
            result: 'added',
            before: {},
            after: {'name': 'Levure', 'brand': 'Nouara'},
            taken: ['name'],
            decidedBy: 'Karim Haddad',
            decidedAt: '2026-09-30T18:00:00.000000Z',
            decisionNote: 'Marque à revoir',
          ),
        ], hasMore: true),
      );

      final page = read(await repository.getChecks(const ChecksQuery(), 1));

      expect(page.hasMore, isTrue);
      final [waiting, decided] = page.items;
      expect(waiting.id, 31);
      expect(waiting.result, CheckResult.corrected);
      expect(waiting.state, CheckState.waiting);
      expect(waiting.isOpposed, isTrue);
      expect(waiting.barcode, '6130012345678');
      expect(waiting.before, {'name': 'Semoule fine', 'weight_grams': null});
      expect(waiting.after['weight_grams'], 1000);
      expect(waiting.note, 'Nouveau paquet');
      expect(waiting.by, 'Yacine Manager');
      // On the phone's clock
      expect(waiting.checkedAt, DateTime.utc(2026, 9, 30, 9, 12).toLocal());
      expect(waiting.shop, 'Superette Nour · Blida');
      expect(waiting.product?.name, 'Semoule');

      expect(decided.state, CheckState.applied);
      expect(decided.isOpposed, isFalse);
      expect(decided.taken, ['name']);
      expect(decided.decidedBy, 'Karim Haddad');
      expect(decided.decidedAt, DateTime.utc(2026, 9, 30, 18).toLocal());
      expect(decided.decisionNote, 'Marque à revoir');
      expect(decided.shop, isNull);
      expect(decided.product, isNull);
    });

    test('made in a shop whose city is not written, or said in a word this '
        'app does not know yet', () async {
      backend.reply(
        'GET',
        path,
        body: catalogRowsJson('checks', [
          catalogCheckJson(
            result: 'weighed',
            state: 'sleeping',
            visit: {'uuid': 'v-1', 'place': 'Superette Nour', 'city': null},
          ),
        ]),
      );

      final page = read(await repository.getChecks(const ChecksQuery(), 1));
      expect(page.hasMore, isFalse);
      expect(page.items.single.shop, 'Superette Nour');
      expect(page.items.single.result, CheckResult.corrected);
      expect(page.items.single.state, CheckState.applied);
    });

    test('are asked for by what became of them, their product, their visit or '
        'their shop', () async {
      backend.reply('GET', path, body: catalogRowsJson('checks', []));
      Future<Map<String, dynamic>> asked(ChecksQuery query, int page) async {
        read(await repository.getChecks(query, page));
        return backend.last('GET', path).query;
      }

      expect(await asked(const ChecksQuery(), 1), {'page': 1, 'per_page': 10});
      for (final (query, filter) in [
        (const ChecksQuery(state: CheckState.waiting), {'state': 'waiting'}),
        (const ChecksQuery(result: CheckResult.toFinish), {
          'result': 'to_finish',
        }),
        (const ChecksQuery(productId: 4), {'product_id': 4}),
        (const ChecksQuery(visit: 'v-1'), {'visit': 'v-1'}),
        (const ChecksQuery(place: 'Superette Nour', city: 'Blida'), {
          'place': 'Superette Nour',
          'city': 'Blida',
        }),
      ]) {
        expect(
          await asked(query, 2),
          {'page': 2, 'per_page': 10, ...filter},
          reason: '$filter',
        );
      }
    });

    test('not read: the server\'s reason, or the network\'s', () async {
      backend.reply('GET', path, status: 403, body: failure('Accès refusé'));
      expect(
        refused(await repository.getChecks(const ChecksQuery(), 1)),
        const ServerFailure('Accès refusé'),
      );
      backend.fail('GET', path, DioExceptionType.connectionError);
      expect(
        refused(await repository.getChecks(const ChecksQuery(), 1)),
        isA<NetworkFailure>(),
      );
    });
  });

  group('a decision', () {
    const path = '/catalog/checks/31/decision';

    test('takes the fields chosen, or refuses them all', () async {
      backend.reply(
        'POST',
        path,
        body: ok({'check': catalogCheckJson(), 'product': null}),
      );

      read(
        await repository.decide(31, isTaken: true, fields: ['name', 'brand']),
      );
      expect(backend.last('POST', path).json, {
        'action': 'accept',
        'fields': ['name', 'brand'],
        'note': '',
      });

      // All of them when none is named
      read(await repository.decide(31, isTaken: false, note: 'Autre produit'));
      expect(backend.last('POST', path).json, {
        'action': 'refuse',
        'note': 'Autre produit',
      });
    });

    test('someone else decided, or the check is gone: known by its own '
        'name', () async {
      for (final (status, name) in [
        (409, BaseCatalogReviewRepository.decidedAlready),
        (404, BaseCatalogReviewRepository.decidedAlready),
        (422, null),
      ]) {
        backend.reply('POST', path, status: status, body: failure('Non'));
        final said = refused(await repository.decide(31, isTaken: true));
        expect(said.message, 'Non');
        expect(said.errorCode, name, reason: '$status');
      }
    });
  });

  test('the visits say where, when, by whom and what was done', () async {
    const path = '/catalog/visits';
    backend.reply(
      'GET',
      path,
      body: catalogRowsJson('visits', [
        catalogVisitJson(address: '12 rue des Frères'),
        catalogVisitJson(city: null, finishedAt: null, by: null),
      ], hasMore: true),
    );

    final page = read(await repository.getVisits(3));

    expect(backend.last('GET', path).query, {'page': 3, 'per_page': 10});
    expect(page.hasMore, isTrue);
    final [done, going] = page.items;
    expect(done.visit.uuid, '5d1f7c52-2f0e-4a53-8f55-0d8f2a6b9c11');
    expect(done.visit.place, 'Superette Nour');
    expect(done.visit.address, '12 rue des Frères');
    expect(done.visit.scanned, 34);
    expect(done.visit.startedAt, DateTime.utc(2026, 9, 30, 9).toLocal());
    expect(
      done.visit.finishedAt,
      DateTime.utc(2026, 9, 30, 11, 30).toLocal(),
    );
    expect(done.by, 'Yacine Manager');
    expect(done.summary.results[CheckResult.confirmed], 20);
    expect(done.summary.checked, 25);
    expect(going.visit.city, '');
    expect(going.visit.finishedAt, isNull);
    expect(going.by, isNull);
  });

  test('how far the work is', () async {
    const path = '/catalog/progress';
    Map<String, int> stands(int imported, int verified) => {
      'imported': imported,
      'verified': verified,
      'to_finish': 0,
      'removed': 0,
    };
    backend.reply(
      'GET',
      path,
      body: ok({
        'statuses': {
          'imported': 12,
          'verified': 5,
          'to_finish': 2,
          'removed': 1,
        },
        'sources': [
          {'source': 'openfoodfacts', ...stands(12, 4)},
          {'source': null, ...stands(0, 1)},
        ],
        'missing': {'photo': 3, 'brand': 2, 'size': 1, 'category': 4},
        'results': {
          'confirmed': 3,
          'corrected': 2,
          'added': 1,
          'to_finish': 2,
          'removed': 1,
        },
        'waiting': 2,
        'categories': [
          {'id': 7, 'name': 'Boissons', ...stands(8, 3)},
          {'id': null, 'name': null, ...stands(4, 2)},
        ],
        'places': [
          {'place': 'Superette Nour', 'city': 'Blida', 'checks': 6},
          {'place': 'Marché', 'city': null, 'checks': 1},
        ],
      }),
    );

    final progress = read(await repository.getProgress());

    expect(progress.statuses, {
      ProductStatus.imported: 12,
      ProductStatus.verified: 5,
      ProductStatus.toFinish: 2,
      ProductStatus.removed: 1,
    });
    // (one taken off is not work to do)
    expect(progress.total, 19);
    expect(progress.sources.first.source, 'openfoodfacts');
    expect(progress.sources.first.statuses[ProductStatus.verified], 4);
    expect(progress.sources.last.source, isNull);
    expect(progress.categories.first.id, 7);
    expect(progress.categories.first.name, 'Boissons');
    expect(progress.categories.first.statuses[ProductStatus.imported], 8);
    expect(progress.categories.last.id, isNull);
    expect(progress.lacking, {
      ProductLack.photo: 3,
      ProductLack.brand: 2,
      ProductLack.size: 1,
    });
    expect(progress.withoutCategory, 4);
    expect(progress.results[CheckResult.toFinish], 2);
    expect(progress.checks, 9);
    expect(progress.waiting, 2);
    expect(progress.places.first.name, 'Superette Nour · Blida');
    expect(progress.places.first.checks, 6);
    expect(progress.places.last.name, 'Marché');
  });
}
