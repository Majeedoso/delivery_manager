import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';

/// The form of a store's product in the manager's hands (the owner's ask,
/// 2026-12-30): what the catalog knows by the name being typed or by a
/// barcode, the product sent, and deleted.
void main() {
  late MockGetCatalogUseCase getCatalog;
  late MockSaveMenuItemUseCase saveItem;
  late MockDeleteMenuItemUseCase deleteItem;

  const refused = Left<Failure, Never>(ServerFailure('Refusé'));
  const code = '6130001000017';
  const draft = MenuItemDraft(restaurantId: 9, name: 'Levure', price: 25);
  const yeast = MenuItem(id: 30, categoryId: 31, name: 'Levure', price: 25);

  CatalogProduct catalogProduct(int id, {String? barcode}) => CatalogProduct(
    id: id,
    name: 'Semoule $id',
    unit: SaleUnit.kg,
    barcode: barcode,
  );
  Right<Failure, CatalogPage> pageOf(List<CatalogProduct> products) =>
      Right(CatalogPage(products: products, hasMore: false));

  ProductFormBloc build() => ProductFormBloc(
    getCatalog: getCatalog,
    saveItem: saveItem,
    deleteItem: deleteItem,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getCatalog = MockGetCatalogUseCase();
    saveItem = MockSaveMenuItemUseCase();
    deleteItem = MockDeleteMenuItemUseCase();
  });

  group('a name being typed', () {
    final many = [for (var id = 1; id <= 10; id++) catalogProduct(id)];

    blocTest<ProductFormBloc, ProductFormState>(
      'brings the first five the catalog knows by it',
      setUp: () => when(
        () => getCatalog(const CatalogQuery(search: 'sem', forShops: true)),
      ).thenAnswer((_) async => pageOf(many)),
      build: build,
      act: (bloc) => bloc.add(const SearchCatalogEvent('sem')),
      expect: () => [ProductFormState(suggestions: many.sublist(0, 5))],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'of one letter, or none, brings nothing',
      build: build,
      seed: () => ProductFormState(suggestions: many),
      act: (bloc) => bloc.add(const SearchCatalogEvent('s')),
      expect: () => const [ProductFormState()],
      verify: (_) => verifyNever(() => getCatalog(any())),
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'is typed whole when the catalog does not answer: nothing is said',
      setUp: () =>
          when(() => getCatalog(any())).thenAnswer((_) async => refused),
      build: build,
      seed: () => ProductFormState(suggestions: many),
      act: (bloc) => bloc.add(const SearchCatalogEvent('sem')),
      expect: () => const [ProductFormState()],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'an answer to older letters, arriving late, is dropped',
      setUp: () {
        final late = Completer<Either<Failure, CatalogPage>>();
        when(
          () => getCatalog(const CatalogQuery(search: 'se', forShops: true)),
        ).thenAnswer((_) => late.future);
        when(() => getCatalog(const CatalogQuery(search: 'sem', forShops: true))).thenAnswer((
          _,
        ) async {
          Future(() => late.complete(pageOf(many)));
          return pageOf([catalogProduct(3)]);
        });
      },
      build: build,
      act: (bloc) => bloc
        ..add(const SearchCatalogEvent('se'))
        ..add(const SearchCatalogEvent('sem')),
      wait: Duration.zero,
      expect: () => [
        ProductFormState(suggestions: [catalogProduct(3)]),
      ],
    );
  });

  group('a barcode', () {
    blocTest<ProductFormBloc, ProductFormState>(
      'finds its product, not one whose name holds these digits',
      setUp: () => when(
        () => getCatalog(const CatalogQuery(search: code, forShops: true)),
      ).thenAnswer(
        (_) async =>
            pageOf([catalogProduct(1), catalogProduct(2, barcode: code)]),
      ),
      build: build,
      act: (bloc) => bloc.add(const FindBarcodeEvent(code)),
      expect: () => [ProductFormState(found: catalogProduct(2, barcode: code))],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'a short one of America finds the product the catalog keeps it whole of',
      setUp: () => when(
        () => getCatalog(const CatalogQuery(search: '06543217', forShops: true)),
      ).thenAnswer(
        (_) async => pageOf([catalogProduct(2, barcode: '065100004327')]),
      ),
      build: build,
      act: (bloc) => bloc.add(const FindBarcodeEvent('06543217')),
      expect: () => [
        ProductFormState(found: catalogProduct(2, barcode: '065100004327')),
      ],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'the catalog does not have is said to be unknown',
      setUp: () => when(
        () => getCatalog(any()),
      ).thenAnswer((_) async => pageOf([catalogProduct(1)])),
      build: build,
      act: (bloc) => bloc.add(const FindBarcodeEvent(code)),
      expect: () => const [ProductFormState(isUnknownBarcode: true)],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'is not unknown because the catalog did not answer',
      setUp: () =>
          when(() => getCatalog(any())).thenAnswer((_) async => refused),
      build: build,
      seed: () => const ProductFormState(isUnknownBarcode: true),
      act: (bloc) => bloc.add(const FindBarcodeEvent(code)),
      expect: () => const [ProductFormState()],
    );
  });

  group('the product', () {
    late Completer<Either<Failure, MenuItem>> answer;
    blocTest<ProductFormBloc, ProductFormState>(
      'is sent once, and given as the server kept it',
      setUp: () {
        answer = Completer();
        when(() => saveItem(draft)).thenAnswer((_) => answer.future);
      },
      build: build,
      act: (bloc) async {
        bloc
          ..add(const SaveProductEvent(draft))
          ..add(const SaveProductEvent(draft));
        await flushAsync();
        answer.complete(const Right(yeast));
      },
      expect: () => const [
        ProductFormState(isSaving: true),
        ProductFormState(saved: yeast),
      ],
      verify: (_) => verify(() => saveItem(any())).called(1),
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'refused, says why',
      setUp: () => when(() => saveItem(any())).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) => bloc.add(const SaveProductEvent(draft)),
      expect: () => const [
        ProductFormState(isSaving: true),
        ProductFormState(actionFailure: 'Refusé'),
      ],
    );

    late Completer<Either<Failure, CatalogPage>> late;
    blocTest<ProductFormBloc, ProductFormState>(
      'sent while its barcode was looked for: the late answer does not fill in '
      'the next one',
      setUp: () {
        late = Completer();
        when(() => getCatalog(any())).thenAnswer((_) => late.future);
        when(
          () => saveItem(any()),
        ).thenAnswer((_) async => const Right(yeast));
      },
      build: build,
      act: (bloc) async {
        bloc
          ..add(const FindBarcodeEvent(code))
          ..add(const SaveProductEvent(draft));
        await flushAsync();
        late.complete(pageOf([catalogProduct(2, barcode: code)]));
      },
      expect: () => const [
        ProductFormState(isSaving: true),
        ProductFormState(saved: yeast),
      ],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'is deleted',
      setUp: () => when(
        () => deleteItem((restaurantId: 9, id: 30)),
      ).thenAnswer((_) async => const Right(unit)),
      build: build,
      act: (bloc) =>
          bloc.add(const DeleteProductEvent((restaurantId: 9, id: 30))),
      expect: () => const [
        ProductFormState(isSaving: true),
        ProductFormState(isDeleted: true),
      ],
    );

    blocTest<ProductFormBloc, ProductFormState>(
      'is kept when the server refuses, and says why',
      setUp: () =>
          when(() => deleteItem(any())).thenAnswer((_) async => refused),
      build: build,
      act: (bloc) =>
          bloc.add(const DeleteProductEvent((restaurantId: 9, id: 30))),
      expect: () => const [
        ProductFormState(isSaving: true),
        ProductFormState(actionFailure: 'Refusé'),
      ],
    );
  });
}
