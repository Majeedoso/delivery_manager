import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/store_categories/data/models/store_category_model.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';

/// The categories of the shops' products in the manager's hands (the owner's
/// ask, 2026-12-27): read whole with the kinds of shops, moved, and one
/// added, edited or deleted; every answer of the server is the whole list.
void main() {
  late MockGetStoreCategoriesUseCase getCategories;
  late MockGetKindsUseCase getKinds;
  late MockSaveStoreCategoryUseCase saveCategory;
  late MockOrderStoreCategoriesUseCase orderCategories;
  late MockDeleteStoreCategoryUseCase deleteCategory;

  final flour = StoreCategoryModel.fromJson(storeCategoryJson());
  final drinks = StoreCategoryModel.fromJson(
    storeCategoryJson(id: 2, nameEn: 'Drinks'),
  );
  final restaurants = KindModel.fromJson(kindJson());
  final stores = KindModel.fromJson(kindJson(id: 2, storeType: 'store'));

  StoreCategoriesBloc build() => StoreCategoriesBloc(
    getCategories: getCategories,
    getKinds: getKinds,
    saveCategory: saveCategory,
    orderCategories: orderCategories,
    deleteCategory: deleteCategory,
  );

  StoreCategoriesState listOf(
    List<StoreCategory> categories, {
    bool isSaving = false,
    bool saved = false,
    String? actionFailure,
  }) => StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: categories,
    kinds: [stores],
    isSaving: isSaving,
    saved: saved,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getCategories = MockGetStoreCategoriesUseCase();
    getKinds = MockGetKindsUseCase();
    saveCategory = MockSaveStoreCategoryUseCase();
    orderCategories = MockOrderStoreCategoriesUseCase();
    deleteCategory = MockDeleteStoreCategoryUseCase();
    when(
      () => getCategories(any()),
    ).thenAnswer((_) async => Right([flour, drinks]));
    when(
      () => getKinds(any()),
    ).thenAnswer((_) async => Right([restaurants, stores]));
  });

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'reads the categories, and the kinds of shops alone',
    build: build,
    act: (bloc) => bloc.add(const LoadStoreCategoriesEvent()),
    expect: () => [
      const StoreCategoriesState(),
      listOf([flour, drinks]),
    ],
  );

  for (final (name, fail) in [
    (
      'the categories',
      () => when(
        () => getCategories(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('Refusé'))),
    ),
    (
      'the kinds',
      () => when(
        () => getKinds(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('Refusé'))),
    ),
  ]) {
    blocTest<StoreCategoriesBloc, StoreCategoriesState>(
      'says why $name could not be read',
      setUp: fail,
      build: build,
      act: (bloc) => bloc.add(const LoadStoreCategoriesEvent()),
      expect: () => const [
        StoreCategoriesState(),
        StoreCategoriesState(
          status: StoreCategoriesStatus.error,
          errorMessage: 'Refusé',
        ),
      ],
    );

    blocTest<StoreCategoriesBloc, StoreCategoriesState>(
      'a list already shown stays when $name cannot be read again',
      setUp: fail,
      build: build,
      seed: () => listOf([flour]),
      act: (bloc) => bloc.add(const LoadStoreCategoriesEvent()),
      expect: () => [
        listOf([flour], actionFailure: 'Refusé'),
      ],
    );
  }

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'and is replaced at once when it can',
    build: build,
    seed: () => listOf([flour]),
    act: (bloc) => bloc.add(const LoadStoreCategoriesEvent()),
    expect: () => [
      listOf([flour, drinks]),
    ],
  );

  const draft = StoreCategoryDraft(
    nameAr: 'المشروبات',
    nameFr: 'Boissons',
    nameEn: 'Drinks',
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'one added: the list is the server\'s answer',
    setUp: () => when(
      () => saveCategory(draft),
    ).thenAnswer((_) async => Right([flour, drinks])),
    build: build,
    seed: () => listOf([flour]),
    act: (bloc) => bloc.add(const SaveStoreCategoryEvent(draft)),
    expect: () => [
      listOf([flour], isSaving: true),
      listOf([flour, drinks], saved: true),
    ],
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'one deleted is not in it any more',
    setUp: () =>
        when(() => deleteCategory(2)).thenAnswer((_) async => Right([flour])),
    build: build,
    seed: () => listOf([flour, drinks]),
    act: (bloc) => bloc.add(const DeleteStoreCategoryEvent(2)),
    expect: () => [
      listOf([flour, drinks], isSaving: true),
      listOf([flour], saved: true),
    ],
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'one still in use is kept, and it says why',
    setUp: () => when(() => deleteCategory(any())).thenAnswer(
      (_) async => const Left(ServerFailure('Des produits l\'utilisent')),
    ),
    build: build,
    seed: () => listOf([flour, drinks]),
    act: (bloc) => bloc.add(const DeleteStoreCategoryEvent(2)),
    expect: () => [
      listOf([flour, drinks], isSaving: true),
      listOf([flour, drinks], actionFailure: 'Des produits l\'utilisent'),
    ],
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'one moved is in its new place at once',
    setUp: () => when(
      () => orderCategories([2, 1]),
    ).thenAnswer((_) async => Right([drinks, flour])),
    build: build,
    seed: () => listOf([flour, drinks]),
    act: (bloc) => bloc.add(const MoveStoreCategoryEvent(0, 1)),
    expect: () => [
      listOf([drinks, flour], isSaving: true),
      listOf([drinks, flour]),
    ],
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'and back in the old one when the server refuses',
    setUp: () => when(
      () => orderCategories(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('No network'))),
    build: build,
    seed: () => listOf([flour, drinks]),
    act: (bloc) => bloc.add(const MoveStoreCategoryEvent(1, 0)),
    expect: () => [
      listOf([drinks, flour], isSaving: true),
      listOf([flour, drinks], actionFailure: 'No network'),
    ],
  );

  blocTest<StoreCategoriesBloc, StoreCategoriesState>(
    'one change at a time: a second tap meanwhile sends nothing',
    setUp: () {
      final answer = Completer<Either<Failure, List<StoreCategory>>>();
      when(() => saveCategory(any())).thenAnswer((_) => answer.future);
    },
    build: build,
    seed: () => listOf([flour, drinks]),
    act: (bloc) => bloc
      ..add(const SaveStoreCategoryEvent(draft))
      ..add(const SaveStoreCategoryEvent(draft))
      ..add(const DeleteStoreCategoryEvent(2))
      ..add(const MoveStoreCategoryEvent(0, 1))
      ..add(const LoadStoreCategoriesEvent()),
    verify: (_) {
      verify(() => saveCategory(draft)).called(1);
      verifyNever(() => deleteCategory(any()));
      verifyNever(() => orderCategories(any()));
      verifyNever(() => getCategories(any()));
    },
  );
}
