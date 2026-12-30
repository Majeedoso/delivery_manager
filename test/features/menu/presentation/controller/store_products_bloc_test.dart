import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/store_products_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';

/// A store's products in the manager's hands (the owner's ask, 2026-12-30):
/// 10 at a time as the list is scrolled, found by their name, switched off or
/// on; and what the form did, shown without reading the list again.
void main() {
  late MockGetProductsUseCase getProducts;
  late MockSaveMenuItemUseCase saveItem;

  const all = ProductsQuery(restaurantId: 9);
  const refused = Left<Failure, Never>(ServerFailure('Refusé'));

  MenuItem product(int id, {String name = 'Semoule', bool isOn = true}) =>
      MenuItem(
        id: id,
        categoryId: 31,
        name: name,
        price: 60,
        isAvailable: isOn,
      );
  List<MenuItem> products(Iterable<int> ids) => [
    for (final id in ids) product(id),
  ];
  Right<Failure, ProductsPage> pageOf(
    Iterable<int> ids, {
    bool hasMore = false,
  }) => Right(ProductsPage(products: products(ids), hasMore: hasMore));

  StoreProductsBloc build() => StoreProductsBloc(
    restaurantId: 9,
    getProducts: getProducts,
    saveItem: saveItem,
  );

  StoreProductsState listOf(
    List<MenuItem> products, {
    ProductsQuery query = all,
    bool hasMore = false,
    bool isLoadingMore = false,
    bool isSaving = false,
    String? actionFailure,
  }) => StoreProductsState(
    query: query,
    status: MenuListStatus.loaded,
    products: products,
    hasMore: hasMore,
    isLoadingMore: isLoadingMore,
    isSaving: isSaving,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getProducts = MockGetProductsUseCase();
    saveItem = MockSaveMenuItemUseCase();
  });

  group('the list', () {
    blocTest<StoreProductsBloc, StoreProductsState>(
      'reads the first page of the store',
      setUp: () => when(
        () => getProducts(all),
      ).thenAnswer((_) async => pageOf([2, 1], hasMore: true)),
      build: build,
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => [
        const StoreProductsState(query: all),
        listOf(products([2, 1]), hasMore: true),
      ],
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'says why it could not be read',
      setUp: () =>
          when(() => getProducts(any())).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) => bloc.add(const LoadProductsEvent()),
      expect: () => const [
        StoreProductsState(query: all),
        StoreProductsState(
          query: all,
          status: MenuListStatus.error,
          errorMessage: 'Refusé',
        ),
      ],
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'an answer to older words, arriving late, is dropped',
      setUp: () {
        final late = Completer<Either<Failure, ProductsPage>>();
        when(
          () => getProducts(const ProductsQuery(restaurantId: 9, search: 'se')),
        ).thenAnswer((_) => late.future);
        when(
          () => getProducts(const ProductsQuery(restaurantId: 9, search: 'sel')),
        ).thenAnswer((_) async {
          Future(() => late.complete(pageOf([1, 2, 3])));
          return pageOf([7]);
        });
      },
      build: build,
      act: (bloc) => bloc
        ..add(const LoadProductsEvent('se'))
        ..add(const LoadProductsEvent('sel')),
      wait: Duration.zero,
      expect: () => [
        const StoreProductsState(
          query: ProductsQuery(restaurantId: 9, search: 'se'),
        ),
        const StoreProductsState(
          query: ProductsQuery(restaurantId: 9, search: 'sel'),
        ),
        listOf(
          products([7]),
          query: const ProductsQuery(restaurantId: 9, search: 'sel'),
        ),
      ],
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'the next page comes after, each product once',
      setUp: () => when(
        () => getProducts(all.nextPage()),
      ).thenAnswer((_) async => pageOf([2, 1])),
      build: build,
      seed: () => listOf(products([3, 2]), hasMore: true),
      act: (bloc) => bloc.add(const LoadMoreProductsEvent()),
      expect: () => [
        listOf(products([3, 2]), hasMore: true, isLoadingMore: true),
        listOf(products([3, 2, 1]), query: all.nextPage()),
      ],
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'nothing is asked when there is no more',
      build: build,
      seed: () => listOf(products([1])),
      act: (bloc) => bloc.add(const LoadMoreProductsEvent()),
      expect: () => const <StoreProductsState>[],
      verify: (_) => verifyNever(() => getProducts(any())),
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'a next page that failed keeps the list and says why, each time it is '
      'asked for',
      setUp: () =>
          when(() => getProducts(any())).thenAnswer((_) async => refused),
      build: build,
      seed: () => listOf(products([1]), hasMore: true),
      act: (bloc) async {
        bloc.add(const LoadMoreProductsEvent());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LoadMoreProductsEvent());
      },
      expect: () {
        final asked = listOf(
          products([1]),
          hasMore: true,
          isLoadingMore: true,
        );
        final failed = listOf(
          products([1]),
          hasMore: true,
          actionFailure: 'Refusé',
        );
        return [asked, failed, asked, failed];
      },
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'a next page of older words is dropped',
      setUp: () {
        final late = Completer<Either<Failure, ProductsPage>>();
        when(() => getProducts(all.nextPage())).thenAnswer((_) => late.future);
        when(
          () => getProducts(const ProductsQuery(restaurantId: 9, search: 'sel')),
        ).thenAnswer((_) async {
          Future(() => late.complete(pageOf([1])));
          return pageOf([7]);
        });
      },
      build: build,
      seed: () => listOf(products([3, 2]), hasMore: true),
      act: (bloc) => bloc
        ..add(const LoadMoreProductsEvent())
        ..add(const LoadProductsEvent('sel')),
      wait: Duration.zero,
      expect: () => [
        listOf(products([3, 2]), hasMore: true, isLoadingMore: true),
        const StoreProductsState(
          query: ProductsQuery(restaurantId: 9, search: 'sel'),
        ),
        listOf(
          products([7]),
          query: const ProductsQuery(restaurantId: 9, search: 'sel'),
        ),
      ],
    );
  });

  group('a switch', () {
    const off = MenuItemDraft(restaurantId: 9, id: 2, isAvailable: false);

    late Completer<Either<Failure, MenuItem>> answer;
    blocTest<StoreProductsBloc, StoreProductsState>(
      'is shown at once, and one at a time',
      setUp: () {
        answer = Completer();
        when(() => saveItem(off)).thenAnswer((_) => answer.future);
      },
      build: build,
      seed: () => listOf(products([2, 1])),
      act: (bloc) async {
        bloc
          ..add(const SwitchProductEvent(2, false))
          ..add(const SwitchProductEvent(1, false));
        await flushAsync();
        answer.complete(Right(product(2, isOn: false)));
      },
      expect: () => [
        listOf([product(2, isOn: false), product(1)], isSaving: true),
        listOf([product(2, isOn: false), product(1)]),
      ],
      verify: (_) => verify(() => saveItem(any())).called(1),
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'refused, is put back, and says why',
      setUp: () => when(() => saveItem(off)).thenAnswer((_) async => refused),
      build: build,
      seed: () => listOf(products([2, 1])),
      act: (bloc) => bloc.add(const SwitchProductEvent(2, false)),
      expect: () => [
        listOf([product(2, isOn: false), product(1)], isSaving: true),
        listOf(products([2, 1]), actionFailure: 'Refusé'),
      ],
    );
  });

  group('what the form did', () {
    blocTest<StoreProductsBloc, StoreProductsState>(
      'a product changed keeps its place',
      build: build,
      seed: () => listOf(products([3, 2, 1]), hasMore: true),
      act: (bloc) => bloc.add(
        ProductChangedEvent(2, product(2, name: 'Semoule extra')),
      ),
      expect: () => [
        listOf([
          product(3),
          product(2, name: 'Semoule extra'),
          product(1),
        ], hasMore: true),
      ],
    );

    blocTest<StoreProductsBloc, StoreProductsState>(
      'one deleted leaves the list, whose last page is then read again: the '
      'products after it moved up',
      setUp: () => when(
        () => getProducts(all.nextPage()),
      ).thenAnswer((_) async => pageOf([for (var id = 14; id > 4; id--) id])),
      build: build,
      seed: () => listOf(
        products([for (var id = 24; id > 4; id--) id]),
        query: all.nextPage(),
        hasMore: true,
      ),
      act: (bloc) async {
        bloc.add(const ProductChangedEvent(20, null));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LoadMoreProductsEvent());
      },
      expect: () {
        final left = products([
          for (var id = 24; id > 4; id--)
            if (id != 20) id,
        ]);
        return [
          listOf(left, hasMore: true),
          listOf(left, hasMore: true, isLoadingMore: true),
          listOf(left, query: all.nextPage()),
        ];
      },
    );
  });
}
