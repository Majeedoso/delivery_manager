import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/store_categories/data/datasource/store_categories_remote_data_source.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/data/repository/store_categories_repository_impl.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/domain/repository/base_store_categories_repository.dart';
import 'package:delivery_manager/features/store_categories/domain/usecases/store_categories_usecases.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseStoreCategoriesRemoteDataSource {}

class _MockRepository extends Mock implements BaseStoreCategoriesRepository {}

/// The categories of the shops' products (the owner's ask, 2026-12-27), on
/// the server's `/manager/store-categories`: every answer gives them all, in
/// the manager's order.
void main() {
  const path = '/manager/store-categories';
  const draft = StoreCategoryDraft(
    nameAr: 'اللحوم',
    nameFr: 'Viandes',
    nameEn: 'Meat',
    kindIds: [7],
  );

  setUpAll(() => registerFallbackValue(draft));

  test('a category reads its names, its kinds and its products', () {
    final category = StoreCategoryModel.fromJson(
      storeCategoryJson(kindIds: [2, 7]),
    );

    expect(category.id, 1);
    expect(category.nameIn('ar'), 'الدقيق والسميد');
    expect(category.nameIn('fr'), 'Farines et semoules');
    expect(category.nameIn('en'), 'Flour & semolina');
    expect(category.kindIds, [2, 7]);
    expect(category.productsCount, 12);
  });

  test('a category is of the kinds it names, of every one when it names none',
      () {
    final meat = StoreCategoryModel.fromJson(storeCategoryJson(kindIds: [7]));
    final bags = StoreCategoryModel.fromJson(storeCategoryJson(kindIds: []));

    expect([meat.isOf(7), meat.isOf(2), meat.isOf(null)], [true, false, true]);
    expect([bags.isOf(7), bags.isOf(2), bags.isOf(null)], [true, true, true]);
  });

  test('the kinds offered are those a category names, in their order', () {
    final kinds = [
      for (final id in [2, 7, 9])
        KindModel.fromJson(kindJson(id: id, storeType: 'store')),
    ];
    final state = StoreCategoriesState(
      kinds: kinds,
      categories: [
        StoreCategoryModel.fromJson(storeCategoryJson(kindIds: [9, 7])),
        StoreCategoryModel.fromJson(storeCategoryJson(id: 2, kindIds: [])),
      ],
    );

    expect(state.usedKinds, [kinds[1], kinds[2]]);
  });

  group('the server', () {
    late FakeBackend backend;
    late StoreCategoriesRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = StoreCategoriesRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    final both = storeCategoriesJson([
      storeCategoryJson(id: 2),
      storeCategoryJson(),
    ]);
    Iterable<int> idsOf(List<StoreCategory> categories) =>
        categories.map((category) => category.id);

    test('gives every category, in their order', () async {
      backend.reply('GET', path, body: both);

      expect(idsOf(await source.getCategories()), [2, 1]);
    });

    test('adds one, and edits one under its id', () async {
      backend
        ..reply('POST', path, status: 201, body: both)
        ..reply('PUT', '$path/2', body: both);
      const names = {
        'name_ar': 'اللحوم',
        'name_fr': 'Viandes',
        'name_en': 'Meat',
      };

      expect(idsOf(await source.saveCategory(draft)), [2, 1]);
      expect(backend.last('POST', path).data, {
        ...names,
        'kind_ids': [7],
      });

      await source.saveCategory(
        const StoreCategoryDraft(
          id: 2,
          nameAr: 'اللحوم',
          nameFr: 'Viandes',
          nameEn: 'Meat',
        ),
      );
      // No kind is said too: it is every shop's again
      expect(backend.last('PUT', '$path/2').data, {
        ...names,
        'kind_ids': <int>[],
      });
    });

    test('orders them: all their ids', () async {
      backend.reply('PUT', '$path/order', body: both);

      expect(idsOf(await source.orderCategories([2, 1])), [2, 1]);
      expect(backend.last('PUT', '$path/order').data, {
        'ids': [2, 1],
      });
    });

    test('deletes one, or says why it is kept', () async {
      backend.reply('DELETE', '$path/2', body: both);
      expect(idsOf(await source.deleteCategory(2)), [2, 1]);

      backend.reply(
        'DELETE',
        '$path/2',
        status: 409,
        body: {'success': false, 'message': 'Des produits l\'utilisent'},
      );
      await expectLater(
        source.deleteCategory(2),
        throwsA(
          isA<ServerException>().having(
            (said) => said.message,
            'message',
            'Des produits l\'utilisent',
          ),
        ),
      );
    });

    test('no network is not the server\'s fault', () async {
      backend.fail('GET', path, DioExceptionType.connectionError);

      await expectLater(
        source.getCategories(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('the repository', () {
    late _MockSource source;
    late StoreCategoriesRepositoryImpl repository;
    final categories = [StoreCategoryModel.fromJson(storeCategoryJson())];

    setUp(() {
      source = _MockSource();
      repository = StoreCategoriesRepositoryImpl(remoteDataSource: source);
    });

    test('hands on what the server answers', () async {
      when(source.getCategories).thenAnswer((_) async => categories);
      when(() => source.saveCategory(any())).thenAnswer((_) async => categories);
      when(() => source.orderCategories([1])).thenAnswer((_) async => categories);
      when(() => source.deleteCategory(2)).thenAnswer((_) async => categories);

      for (final answer in [
        await repository.getCategories(),
        await repository.saveCategory(draft),
        await repository.orderCategories([1]),
        await repository.deleteCategory(2),
      ]) {
        expect(answer, Right<Failure, List<StoreCategory>>(categories));
      }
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
        when(() => source.deleteCategory(2)).thenThrow(error);

        expect(
          await repository.deleteCategory(2),
          Left<Failure, List<StoreCategory>>(failure),
        );
      }
    });
  });

  group('the use cases ask the repository', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    for (final (name, call, use) in [
      (
        'for the categories',
        (BaseStoreCategoriesRepository of) => of.getCategories(),
        (BaseStoreCategoriesRepository of) =>
            GetStoreCategoriesUseCase(of)(const NoParameters()),
      ),
      (
        'to save one',
        (BaseStoreCategoriesRepository of) => of.saveCategory(draft),
        (BaseStoreCategoriesRepository of) => SaveStoreCategoryUseCase(of)(draft),
      ),
      (
        'to order them',
        (BaseStoreCategoriesRepository of) => of.orderCategories([2, 1]),
        (BaseStoreCategoriesRepository of) =>
            OrderStoreCategoriesUseCase(of)([2, 1]),
      ),
      (
        'to delete one',
        (BaseStoreCategoriesRepository of) => of.deleteCategory(2),
        (BaseStoreCategoriesRepository of) => DeleteStoreCategoryUseCase(of)(2),
      ),
    ]) {
      test(name, () {
        return expectPassThrough<List<StoreCategory>>(
          stub: (answer) =>
              when(() => call(repository)).thenAnswer((_) async => answer),
          run: () => use(repository),
          value: [StoreCategoryModel.fromJson(storeCategoryJson())],
          verifyForwarded: () => verify(() => call(repository)).called(1),
        );
      });
    }
  });
}
