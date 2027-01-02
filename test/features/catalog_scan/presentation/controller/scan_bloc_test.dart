import 'dart:async';
import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// One product after the other in front of the camera: what the phone knows of
/// it, what the person says of it, its photo, then the next one.
void main() {
  const barcode = '6134318001610';
  const cola = CatalogProduct(
    id: 812,
    status: ProductStatus.imported,
    name: 'Cola',
    brand: 'Amazone',
    size: '1 L',
    unit: SaleUnit.piece,
    barcode: barcode,
    imageUrl: 'https://x.test/storage/catalog/off/$barcode.jpg',
    storeCategoryId: 12,
  );
  const bare = CatalogProduct(
    id: 1,
    status: ProductStatus.imported,
    name: 'Ifri',
    unit: SaleUnit.piece,
  );
  final photo = File('cola.jpg');
  final desk = ScanDesk(lastSync: DateTime(2027, 1, 10));

  late MockCatalogScanRepository repository;
  late int sent;
  late ScanBloc bloc;
  late List<ScanState> states;

  setUpAll(registerFallbacks);

  setUp(() {
    repository = MockCatalogScanRepository();
    sent = 0;
    when(repository.open).thenAnswer((_) async => desk);
    when(
      () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
    ).thenAnswer((_) async => 'check-1');
    when(() => repository.addPhoto(any(), any())).thenAnswer((_) async {});
    when(() => repository.twinOf(any())).thenAnswer((_) async => null);
    bloc = ScanBloc(repository: repository, send: () => sent++);
    states = [];
    final watching = bloc.stream.listen(states.add);
    addTearDown(watching.cancel);
    addTearDown(bloc.close);
  });

  Future<void> add(ScanEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  /// The camera reads [barcode], of which the phone knows [found].
  Future<void> scan(FoundProduct found, [String code = barcode]) async {
    when(() => repository.scan(code)).thenAnswer((_) async => found);
    await add(CodeReadEvent(code));
  }

  List<CatalogDraft> kept({required bool awaitingPhoto}) => verify(
    () => repository.keep(captureAny(), awaitsPhoto: awaitingPhoto),
  ).captured.cast();

  CatalogProduct at(ProductStatus status) => CatalogProduct(
    id: 812,
    status: status,
    name: 'Cola',
    unit: SaleUnit.piece,
    barcode: barcode,
  );

  test('opens on what the phone holds', () async {
    await add(const OpenScanEvent());

    expect(bloc.state.desk, desk);
  });

  group('a barcode read', () {
    test('shows its product, which waits for an answer', () async {
      await scan(const FoundProduct(product: cola));

      final card = bloc.state.card!;
      expect(card.barcode, barcode);
      expect(card.found.product, cola);
      expect(card.awaitsAnswer, isTrue);
    });

    test('counts in the visit at once, whatever is said of it', () async {
      final visit = ShopVisit(
        uuid: 'v',
        place: 'Superette Nour',
        scanned: 5,
        startedAt: DateTime(2027, 1, 10),
      );
      when(repository.open).thenAnswer((_) async => ScanDesk(visit: visit));
      await scan(const FoundProduct(product: cola));

      expect(bloc.state.desk!.visit!.scanned, 5);
      expect(bloc.state.card, isNotNull);
    });

    test('of no product waits for one too', () async {
      await scan(const FoundProduct());

      expect(bloc.state.card!.awaitsAnswer, isTrue);
      expect(bloc.state.card!.isShopCode, isFalse);
    });

    test('of a product to finish waits for it', () async {
      await scan(FoundProduct(product: at(ProductStatus.toFinish)));

      expect(bloc.state.card!.awaitsAnswer, isTrue);
    });

    test('that a shop prints for itself waits for nothing', () async {
      await scan(const FoundProduct(), '2000000000015');

      expect(bloc.state.card!.isShopCode, isTrue);
      expect(bloc.state.card!.awaitsAnswer, isFalse);
    });

    test('of a product verified, removed or just checked waits for '
        'nothing', () async {
      for (final found in [
        FoundProduct(product: at(ProductStatus.verified)),
        FoundProduct(product: at(ProductStatus.removed)),
        FoundProduct(
          product: at(ProductStatus.toFinish),
          checkedAt: DateTime(2027, 1, 10),
        ),
      ]) {
        await scan(found);
        expect(bloc.state.card!.awaitsAnswer, isFalse, reason: '$found');
      }
    });

    test('may be passed', () async {
      await scan(const FoundProduct(product: cola));
      await add(const CloseCardEvent());

      expect(bloc.state.card, isNull);
      verifyNever(
        () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
      );
    });
  });

  group('"It is right"', () {
    test('verifies the product as it is, then its photo is taken, and only '
        'then it is sent', () async {
      await scan(const FoundProduct(product: cola));
      await add(const ConfirmProductEvent(takesPhoto: true));

      expect(kept(awaitingPhoto: true), [CatalogDraft.of(cola)]);
      expect(bloc.state.card, isNull);
      expect(bloc.state.photoOf, 'check-1');
      expect(bloc.state.kept!.label, 'Cola Amazone 1 L');
      expect(sent, 0);

      await add(PhotoTakenEvent(photo));
      verify(() => repository.addPhoto('check-1', photo)).called(1);
      expect(bloc.state.photoOf, isNull);
      expect(sent, 1);
    });

    test('goes without a photo when none was taken', () async {
      await scan(const FoundProduct(product: cola));
      await add(const ConfirmProductEvent(takesPhoto: true));
      await add(const PhotoTakenEvent(null));

      verify(() => repository.addPhoto('check-1', null)).called(1);
      expect(sent, 1);
    });

    test('takes the photo of a product that has none, unasked', () async {
      await scan(const FoundProduct(product: bare));
      await add(const ConfirmProductEvent());

      expect(bloc.state.photoOf, 'check-1');
    });

    test('keeps the photo it has, sent or not', () async {
      for (final found in [
        const FoundProduct(product: cola),
        FoundProduct(product: bare, photo: photo),
      ]) {
        await scan(found);
        await add(const ConfirmProductEvent());
        expect(bloc.state.photoOf, isNull);
      }

      expect(kept(awaitingPhoto: false), hasLength(2));
      expect(sent, 2);
    });

    test('takes the category chosen on the card, offered again for the next '
        'product', () async {
      await scan(FoundProduct(product: at(ProductStatus.imported)));
      await add(const ConfirmProductEvent(categoryId: 7));

      expect(kept(awaitingPhoto: true).single.storeCategoryId, 7);
      expect(bloc.state.categoryId, 7);
    });

    test('tapped twice is said once', () async {
      await scan(const FoundProduct(product: cola));
      bloc
        ..add(const ConfirmProductEvent())
        ..add(const ConfirmProductEvent());
      await pumpEventQueue();

      expect(kept(awaitingPhoto: false), hasLength(1));
    });
  });

  group('"Finish later"', () {
    test('keeps the barcode of a product that is not in the catalog, with its '
        'photo', () async {
      await scan(const FoundProduct());
      await add(const FinishLaterEvent());

      expect(kept(awaitingPhoto: true), [
        const CatalogDraft(
          status: ProductStatus.toFinish,
          name: '',
          unit: SaleUnit.piece,
          barcode: barcode,
        ),
      ]);
      expect(bloc.state.photoOf, 'check-1');
      // It has no name to say
      expect(bloc.state.kept!.label, barcode);
    });

    test('puts aside one that is, as it stands', () async {
      await scan(const FoundProduct(product: cola));
      await add(const FinishLaterEvent());

      expect(kept(awaitingPhoto: false), [
        CatalogDraft.of(cola, status: ProductStatus.toFinish),
      ]);
    });
  });

  group('the form', () {
    const added = CatalogDraft(
      name: 'Cola',
      brand: 'Amazone',
      size: '1 L',
      unit: SaleUnit.piece,
      barcode: '6130012345678',
      storeCategoryId: 9,
    );

    test('is kept with its photo, and sent', () async {
      await scan(const FoundProduct());
      await add(const SaveDraftEvent(added));

      expect(kept(awaitingPhoto: false), [added]);
      expect(bloc.state.card, isNull);
      expect(bloc.state.photoOf, isNull);
      expect(bloc.state.kept!.label, 'Cola Amazone 1 L');
      expect(bloc.state.categoryId, 9);
      expect(sent, 1);
    });

    test('two products kept one after the other are two, even when they read '
        'the same', () async {
      await add(const SaveDraftEvent(added));
      final first = bloc.state.kept;
      when(
        () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
      ).thenAnswer((_) async => 'check-2');
      await add(const SaveDraftEvent(added));

      expect(bloc.state.kept, isNot(first));
    });

    test('of a new product that reads as another asks first, each '
        'time', () async {
      when(() => repository.twinOf(added)).thenAnswer((_) async => cola);
      await add(const SaveDraftEvent(added));
      await add(const SaveDraftEvent(added));

      expect([for (final state in states) state.twin], [cola, null, cola]);
      verifyNever(
        () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
      );

      await add(const SaveDraftEvent(added, isAnother: true));
      expect(kept(awaitingPhoto: false), [added]);
      expect(bloc.state.twin, isNull);
    });

    test('of a product the catalog has is not asked about', () async {
      when(() => repository.twinOf(any())).thenAnswer((_) async => cola);
      await add(SaveDraftEvent(added.onto(cola)));

      expect(kept(awaitingPhoto: false), [added.onto(cola)]);
    });
  });

  group('a phone that cannot write', () {
    test('says so each time, and leaves the product on its card', () async {
      when(
        () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
      ).thenThrow(const FileSystemException('full'));
      await scan(const FoundProduct(product: cola));
      states.clear();
      await add(const ConfirmProductEvent());
      await add(const ConfirmProductEvent());

      expect([for (final state in states) state.hasFailed], [true, false, true]);
      expect(bloc.state.card!.found.product, cola);
      expect(sent, 0);
    });

    test('sends the check without its photo', () async {
      when(
        () => repository.addPhoto(any(), any()),
      ).thenThrow(const FileSystemException('full'));
      await scan(const FoundProduct(product: cola));
      await add(const ConfirmProductEvent(takesPhoto: true));
      await add(PhotoTakenEvent(photo));

      expect(bloc.state.hasFailed, isTrue);
      expect(bloc.state.photoOf, isNull);
      expect(sent, 1);
    });
  });

  test('a visit is kept, read again and sent', () async {
    final visit = ShopVisit(
      uuid: 'v',
      place: 'Superette Nour',
      startedAt: DateTime(2027, 1, 10),
    );
    when(() => repository.saveVisit(visit)).thenAnswer((_) async {
      when(repository.open).thenAnswer((_) async => ScanDesk(visit: visit));
    });
    await add(SaveVisitEvent(visit));

    expect(bloc.state.desk!.visit, visit);
    expect(sent, 1);
  });

  test('a check goes its way when the page is left meanwhile', () async {
    final writing = Completer<String>();
    when(
      () => repository.keep(any(), awaitsPhoto: any(named: 'awaitsPhoto')),
    ).thenAnswer((_) => writing.future);
    await add(
      const SaveDraftEvent(CatalogDraft(name: 'Cola', unit: SaleUnit.piece)),
    );
    final closing = bloc.close();
    writing.complete('check-1');
    await closing;

    expect(sent, 1);
  });
}
