import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/data/datasource/catalog_remote_data_source.dart';
import 'package:delivery_manager/features/catalog/data/models/catalog_product_model.dart';
import 'package:delivery_manager/features/catalog/data/repository/catalog_repository_impl.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/domain/repository/base_catalog_repository.dart';
import 'package:delivery_manager/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/platform.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseCatalogRemoteDataSource {}

class _MockRepository extends Mock implements BaseCatalogRepository {}

/// The catalog the shops choose their products from (the owner's ask,
/// 2026-12-23), on the server's `/manager/catalog-products`: listed by name,
/// 10 at a time, found by a name or a barcode, added to and edited, with a
/// photo or without. It never says a price: each shop sets its own.
void main() {
  const path = '/manager/catalog-products';

  setUpAll(() {
    registerFallbackValue(const CatalogQuery());
    registerFallbackValue(
      const CatalogDraft(name: '', unit: SaleUnit.piece, storeCategoryId: 0),
    );
  });

  group('a product', () {
    test('reads its name, its unit, its barcode, its photo and its category', () {
      final product = CatalogProductModel.fromJson(catalogProductJson());

      expect(product.id, 4);
      expect(product.name, 'Semoule fine');
      expect(product.unit, SaleUnit.kg);
      expect(product.barcode, '6130012345676');
      expect(product.imageUrl, 'http://test.local/storage/catalog/semoule.jpg');
      expect(product.storeCategoryId, 1);
    });

    test('one by the piece says what it weighs, once it is weighed', () {
      CatalogProduct weighing(int? grams) => CatalogProductModel.fromJson(
        catalogProductJson(unit: 'piece', weightGrams: grams),
      );

      expect(weighing(500).weightGrams, 500);
      expect(weighing(null).weightGrams, isNull);
    });

    test('has no barcode, photo or category until it is given them', () {
      final product = CatalogProductModel.fromJson(
        catalogProductJson(
          unit: 'piece',
          barcode: null,
          imageUrl: null,
          storeCategoryId: null,
        ),
      );

      expect(product.unit, SaleUnit.piece);
      expect(product.barcode, isNull);
      expect(product.imageUrl, isNull);
      expect(product.storeCategoryId, isNull);
    });

    test('a unit this app does not know yet reads as the piece', () {
      expect(
        CatalogProductModel.fromJson(catalogProductJson(unit: 'litre')).unit,
        SaleUnit.piece,
      );
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late CatalogRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = CatalogRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('lists 10 products', () async {
      backend.reply(
        'GET',
        path,
        body: catalogPageJson([
          catalogProductJson(id: 1),
          catalogProductJson(id: 2),
        ], hasMore: true),
      );

      final page = await source.getProducts(const CatalogQuery());

      expect(backend.last('GET', path).query, {'page': 1, 'per_page': 10});
      expect(page.products.map((product) => product.id), [1, 2]);
      expect(page.hasMore, isTrue);
    });

    test('finds by words, and says when there is no more', () async {
      backend.reply(
        'GET',
        path,
        body: catalogPageJson([catalogProductJson()], currentPage: 2),
      );

      final page = await source.getProducts(
        const CatalogQuery(search: 'sem', page: 2),
      );

      expect(backend.last('GET', path).query, {
        'page': 2,
        'per_page': 10,
        'search': 'sem',
      });
      expect(page.hasMore, isFalse);
    });

    test('keeps one category, those without one, or a kind of shops', () async {
      backend.reply('GET', path, body: catalogPageJson([]));
      Future<Map<String, dynamic>> asked(CatalogQuery query) async {
        await source.getProducts(query);
        return backend.last('GET', path).query..remove('per_page');
      }

      expect(await asked(const CatalogQuery(categoryId: 3)), {
        'page': 1,
        'store_category_id': 3,
      });
      expect(
        await asked(
          const CatalogQuery(categoryId: CatalogQuery.withoutCategory),
        ),
        {'page': 1, 'store_category_id': 'none'},
      );
      expect(await asked(const CatalogQuery(kindId: 7).nextPage()), {
        'page': 2,
        'kind_id': 7,
      });
    });

    test('adds a product without a photo', () async {
      backend.reply(
        'POST',
        path,
        status: 201,
        body: ok(catalogProductJson(id: 30)),
      );

      final saved = await source.saveProduct(
        const CatalogDraft(
          name: 'Levure',
          unit: SaleUnit.piece,
          weightGrams: 500,
          barcode: '6130012345676',
          storeCategoryId: 3,
        ),
      );

      expect(backend.last('POST', path).data, {
        'name': 'Levure',
        'unit': 'piece',
        'weight_grams': 500,
        'barcode': '6130012345676',
        'store_category_id': 3,
      });
      expect(saved.id, 30);
    });

    test('edits one: no weight, no barcode and no photo any more are sent '
        'empty', () async {
      backend.reply('PUT', '$path/4', body: ok(catalogProductJson()));

      await source.saveProduct(
        const CatalogDraft(
          id: 4,
          name: 'Semoule fine',
          unit: SaleUnit.kg,
          storeCategoryId: 1,
          withoutPhoto: true,
        ),
      );

      expect(backend.last('PUT', '$path/4').data, {
        'name': 'Semoule fine',
        'unit': 'kg',
        'weight_grams': '',
        'barcode': '',
        'store_category_id': 1,
        'image': '',
      });
    });

    test('a photo goes in a form, which PHP reads from a POST only, and which '
        'can be sent again', () async {
      final photo = File('${testTempFolder.path}/semoule.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      RequestOptions? sent;
      final source = CatalogRemoteDataSource(
        dio: testDio(
          backend,
          interceptors: [
            InterceptorsWrapper(
              onRequest: (options, handler) {
                sent = options;
                handler.next(options);
              },
            ),
          ],
        ),
        logger: silentLogger(),
      );
      backend
        ..reply('POST', path, status: 201, body: ok(catalogProductJson()))
        ..reply('POST', '$path/4', body: ok(catalogProductJson()));

      await source.saveProduct(
        CatalogDraft(
          name: 'Semoule',
          unit: SaleUnit.kg,
          storeCategoryId: 1,
          photo: photo,
        ),
      );
      final added = backend.last('POST', path).data as FormData;
      expect(
        Map.fromEntries(added.fields),
        {
          'name': 'Semoule',
          'unit': 'kg',
          'weight_grams': '',
          'barcode': '',
          'store_category_id': '1',
        },
      );
      expect(added.files.single.key, 'image');
      expect(added.files.single.value.filename, 'semoule.jpg');
      // RetryInterceptor builds the form again from it: a form is read once
      expect(sent!.extra['originalData'], {
        'name': 'Semoule',
        'unit': 'kg',
        'weight_grams': '',
        'barcode': '',
        'store_category_id': 1,
        'image': photo,
      });

      await source.saveProduct(
        CatalogDraft(
          id: 4,
          name: 'Semoule',
          unit: SaleUnit.kg,
          storeCategoryId: 1,
          photo: photo,
        ),
      );
      final edited = backend.last('POST', '$path/4').data as FormData;
      expect(
        Map.fromEntries(edited.fields),
        {
          'name': 'Semoule',
          'unit': 'kg',
          'weight_grams': '',
          'barcode': '',
          'store_category_id': '1',
          '_method': 'PUT',
        },
      );
    });

    test('a refusal gives the server\'s own reason', () async {
      backend.reply(
        'POST',
        path,
        status: 422,
        body: validationFailure({
          'barcode': ['Un autre produit du catalogue porte ce code-barres'],
        }),
      );

      await expectLater(
        source.saveProduct(
          const CatalogDraft(
            name: 'Levure',
            unit: SaleUnit.piece,
            storeCategoryId: 3,
          ),
        ),
        throwsA(
          isA<ServerException>().having(
            (said) => said.message,
            'message',
            'Un autre produit du catalogue porte ce code-barres',
          ),
        ),
      );
    });

    test('no network is not the server\'s fault', () async {
      backend.fail('GET', path, DioExceptionType.connectionError);

      await expectLater(
        source.getProducts(const CatalogQuery()),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('the repository', () {
    late _MockSource source;
    late CatalogRepositoryImpl repository;

    setUp(() {
      source = _MockSource();
      repository = CatalogRepositoryImpl(remoteDataSource: source);
    });

    test('hands on what the server answers', () async {
      final page = CatalogPageModel.fromJson(
        catalogPageJson([catalogProductJson()])['data'] as Map<String, dynamic>,
      );
      final product = CatalogProductModel.fromJson(catalogProductJson());
      when(() => source.getProducts(any())).thenAnswer((_) async => page);
      when(() => source.saveProduct(any())).thenAnswer((_) async => product);

      expect(
        await repository.getProducts(const CatalogQuery()),
        Right<Failure, CatalogPage>(page),
      );
      expect(
        await repository.saveProduct(
          const CatalogDraft(
            name: 'Semoule fine',
            unit: SaleUnit.kg,
            storeCategoryId: 1,
          ),
        ),
        Right<Failure, CatalogProduct>(product),
      );
    });

    test('turns each failure into its own kind', () async {
      for (final (error, failure) in [
        (
          const ServerException(message: 'Refusé', errorCode: 'NOT_FOUND'),
          const ServerFailure('Refusé', errorCode: 'NOT_FOUND'),
        ),
        (
          const NetworkException(message: 'Request timeout'),
          const NetworkFailure('Request timeout'),
        ),
      ]) {
        when(() => source.getProducts(any())).thenThrow(error);

        expect(
          await repository.getProducts(const CatalogQuery()),
          Left<Failure, CatalogPage>(failure),
        );
      }
    });
  });

  group('the use cases ask the repository', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('for the products', () {
      const query = CatalogQuery(search: 'sem');
      return expectPassThrough<CatalogPage>(
        stub: (answer) => when(
          () => repository.getProducts(query),
        ).thenAnswer((_) async => answer),
        run: () => GetCatalogUseCase(repository)(query),
        value: const CatalogPage(products: [], hasMore: false),
        verifyForwarded: () =>
            verify(() => repository.getProducts(query)).called(1),
      );
    });

    test('to save one', () {
      const draft = CatalogDraft(
        name: 'Levure',
        unit: SaleUnit.piece,
        storeCategoryId: 3,
      );
      return expectPassThrough<CatalogProduct>(
        stub: (answer) => when(
          () => repository.saveProduct(draft),
        ).thenAnswer((_) async => answer),
        run: () => SaveCatalogProductUseCase(repository)(draft),
        value: const CatalogProduct(id: 1, name: 'Levure', unit: SaleUnit.piece),
        verifyForwarded: () =>
            verify(() => repository.saveProduct(draft)).called(1),
      );
    });
  });
}
