import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// The shops' catalog in the manager's hands (the owner's ask, 2026-12-23):
/// the list, 10 at a time as it is scrolled, found by words; and a product
/// sent from its form. Each page holds its own bloc.
void main() {
  late MockGetCatalogUseCase getCatalog;
  late MockSaveCatalogProductUseCase saveProduct;

  CatalogProduct product(int id, [String name = 'Semoule']) =>
      CatalogProduct(id: id, name: name, unit: SaleUnit.kg);
  CatalogPage pageOf(List<int> ids, {bool hasMore = false}) =>
      CatalogPage(products: [for (final id in ids) product(id)], hasMore: hasMore);

  const draft = CatalogDraft(
    name: 'Levure',
    unit: SaleUnit.piece,
    storeCategoryId: 3,
  );

  CatalogBloc build() =>
      CatalogBloc(getCatalog: getCatalog, saveProduct: saveProduct);

  CatalogState listOf(
    List<int> ids, {
    bool hasMore = false,
    bool isLoadingMore = false,
    String search = '',
    int page = 1,
    String? actionFailure,
  }) => CatalogState(
    query: CatalogQuery(search: search, page: page),
    status: CatalogStatus.loaded,
    products: [for (final id in ids) product(id)],
    hasMore: hasMore,
    isLoadingMore: isLoadingMore,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getCatalog = MockGetCatalogUseCase();
    saveProduct = MockSaveCatalogProductUseCase();
  });

  group('the list', () {
    blocTest<CatalogBloc, CatalogState>(
      'reads the first page',
      setUp: () => when(
        () => getCatalog(const CatalogQuery()),
      ).thenAnswer((_) async => Right(pageOf([1, 2], hasMore: true))),
      build: build,
      act: (bloc) => bloc.add(const LoadCatalogEvent()),
      expect: () => [
        const CatalogState(),
        listOf([1, 2], hasMore: true),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'says why it could not be read',
      setUp: () => when(
        () => getCatalog(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('Refusé'))),
      build: build,
      act: (bloc) => bloc.add(const LoadCatalogEvent()),
      expect: () => const [
        CatalogState(),
        CatalogState(status: CatalogStatus.error, errorMessage: 'Refusé'),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'an answer to older words, arriving late, is dropped',
      setUp: () {
        final late = Completer<Either<Failure, CatalogPage>>();
        when(
          () => getCatalog(const CatalogQuery(search: 'se')),
        ).thenAnswer((_) => late.future);
        when(() => getCatalog(const CatalogQuery(search: 'sel'))).thenAnswer((
          _,
        ) async {
          Future(() => late.complete(Right(pageOf([1, 2, 3]))));
          return Right(pageOf([9]));
        });
      },
      build: build,
      act: (bloc) => bloc
        ..add(const LoadCatalogEvent(CatalogQuery(search: 'se')))
        ..add(const LoadCatalogEvent(CatalogQuery(search: 'sel'))),
      wait: Duration.zero,
      expect: () => [
        const CatalogState(query: CatalogQuery(search: 'se')),
        const CatalogState(query: CatalogQuery(search: 'sel')),
        listOf([9], search: 'sel'),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'the next page comes after, each product once',
      setUp: () => when(
        () => getCatalog(const CatalogQuery(page: 2)),
      ).thenAnswer((_) async => Right(pageOf([2, 3]))),
      build: build,
      seed: () => listOf([1, 2], hasMore: true),
      act: (bloc) => bloc.add(const LoadMoreCatalogEvent()),
      expect: () => [
        listOf([1, 2], hasMore: true, isLoadingMore: true),
        listOf([1, 2, 3], page: 2),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'nothing is asked when there is no more',
      build: build,
      seed: () => listOf([1]),
      act: (bloc) => bloc.add(const LoadMoreCatalogEvent()),
      expect: () => const <CatalogState>[],
      verify: (_) => verifyNever(() => getCatalog(any())),
    );

    blocTest<CatalogBloc, CatalogState>(
      'a next page that failed keeps the list, and says why once',
      setUp: () => when(
        () => getCatalog(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('No network'))),
      build: build,
      seed: () => listOf([1], hasMore: true),
      act: (bloc) async {
        bloc.add(const LoadMoreCatalogEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ClearCatalogFailureEvent());
      },
      expect: () => [
        listOf([1], hasMore: true, isLoadingMore: true),
        listOf([1], hasMore: true, actionFailure: 'No network'),
        listOf([1], hasMore: true),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'a product edited is shown in its place, a new one first',
      build: build,
      seed: () => listOf([1, 2]),
      act: (bloc) => bloc
        ..add(CatalogProductSavedEvent(product(2, 'Semoule extra')))
        ..add(CatalogProductSavedEvent(product(7, 'Levure'))),
      expect: () => [
        CatalogState(
          status: CatalogStatus.loaded,
          products: [product(1), product(2, 'Semoule extra')],
        ),
        CatalogState(
          status: CatalogStatus.loaded,
          products: [
            product(7, 'Levure'),
            product(1),
            product(2, 'Semoule extra'),
          ],
        ),
      ],
    );

    const unsorted = CatalogQuery(categoryId: CatalogQuery.withoutCategory);
    const sorted = CatalogProduct(
      id: 2,
      name: 'Semoule',
      unit: SaleUnit.kg,
      storeCategoryId: 3,
    );

    blocTest<CatalogBloc, CatalogState>(
      'a product that left the category shown: the list is read again, or its '
      'next page would skip one',
      setUp: () => when(
        () => getCatalog(unsorted),
      ).thenAnswer((_) async => Right(pageOf([1, 3], hasMore: true))),
      build: build,
      seed: () => CatalogState(
        query: unsorted.nextPage(),
        status: CatalogStatus.loaded,
        products: [product(1), product(2)],
        hasMore: true,
      ),
      act: (bloc) => bloc.add(const CatalogProductSavedEvent(sorted)),
      expect: () => [
        const CatalogState(query: unsorted),
        CatalogState(
          query: unsorted,
          status: CatalogStatus.loaded,
          products: [product(1), product(3)],
          hasMore: true,
        ),
      ],
    );

    for (final (why, query, after) in const [
      (
        'taken off, it leaves the verified ones',
        CatalogQuery(),
        CatalogProduct(
          id: 2,
          name: 'Semoule',
          unit: SaleUnit.kg,
          status: ProductStatus.removed,
        ),
      ),
      (
        'with its photo, it leaves those without one',
        CatalogQuery(missing: ProductLack.photo),
        CatalogProduct(
          id: 2,
          name: 'Semoule',
          unit: SaleUnit.kg,
          imageUrl: 'http://test.local/storage/catalog/semoule.jpg',
        ),
      ),
    ]) {
      blocTest<CatalogBloc, CatalogState>(
        '$why: the list is read again',
        setUp: () => when(
          () => getCatalog(query),
        ).thenAnswer((_) async => Right(pageOf([1]))),
        build: build,
        seed: () => CatalogState(
          query: query,
          status: CatalogStatus.loaded,
          products: [product(1), product(2)],
        ),
        act: (bloc) => bloc.add(CatalogProductSavedEvent(after)),
        expect: () => [
          CatalogState(query: query),
          CatalogState(
            query: query,
            status: CatalogStatus.loaded,
            products: [product(1)],
          ),
        ],
      );
    }

    blocTest<CatalogBloc, CatalogState>(
      'on the whole list it stays in its place, and so does one that kept its '
      'category',
      build: build,
      seed: () => listOf([1, 2]),
      act: (bloc) => bloc.add(const CatalogProductSavedEvent(sorted)),
      expect: () => [
        CatalogState(
          status: CatalogStatus.loaded,
          products: [product(1), sorted],
        ),
      ],
      verify: (_) => verifyNever(() => getCatalog(any())),
    );

    blocTest<CatalogBloc, CatalogState>(
      'saved over a list that was never read: it is read then',
      setUp: () => when(
        () => getCatalog(any()),
      ).thenAnswer((_) async => Right(pageOf([7]))),
      build: build,
      seed: () => const CatalogState(
        status: CatalogStatus.error,
        errorMessage: 'No network',
      ),
      act: (bloc) => bloc.add(CatalogProductSavedEvent(product(7))),
      expect: () => [
        const CatalogState(),
        listOf([7]),
      ],
    );
  });

  group('the form', () {
    blocTest<CatalogBloc, CatalogState>(
      'sends the product, and gives it as the server kept it',
      setUp: () => when(
        () => saveProduct(draft),
      ).thenAnswer((_) async => Right(product(30, 'Levure'))),
      build: build,
      act: (bloc) => bloc.add(const SaveCatalogProductEvent(draft)),
      expect: () => [
        const CatalogState(isSaving: true),
        CatalogState(saved: product(30, 'Levure')),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'refused, it says why and can be sent again',
      setUp: () => when(
        () => saveProduct(draft),
      ).thenAnswer((_) async => const Left(ServerFailure('Déjà pris'))),
      build: build,
      act: (bloc) => bloc.add(const SaveCatalogProductEvent(draft)),
      expect: () => const [
        CatalogState(isSaving: true),
        CatalogState(actionFailure: 'Déjà pris'),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'two taps send it once',
      setUp: () => when(
        () => saveProduct(draft),
      ).thenAnswer((_) => Future(() => Right(product(30)))),
      build: build,
      act: (bloc) => bloc
        ..add(const SaveCatalogProductEvent(draft))
        ..add(const SaveCatalogProductEvent(draft)),
      wait: Duration.zero,
      verify: (_) => verify(() => saveProduct(draft)).called(1),
    );
  });
}
