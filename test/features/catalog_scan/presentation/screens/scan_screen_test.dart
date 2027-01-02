import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/scan_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/shop_product_screen.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/to_send_sheet.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/visit_sheet.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// Scan mode: a product in front of the camera, what the phone knows of it,
/// and one tap to answer.
void main() {
  final en = AppLocalizationsEn();
  const barcode = '6134318001610';
  const categories = [
    StoreCategory(
      id: 12,
      nameAr: 'المشروبات',
      nameFr: 'Boissons',
      nameEn: 'Drinks',
    ),
    StoreCategory(id: 13, nameAr: 'الحليب', nameFr: 'Lait', nameEn: 'Milk'),
  ];
  const cola = CatalogProduct(
    id: 812,
    status: ProductStatus.imported,
    name: 'Cola',
    brand: 'Amazone',
    size: '1 L',
    unit: SaleUnit.piece,
    barcode: barcode,
    storeCategoryId: 12,
    source: 'openfoodfacts',
  );
  final visit = ShopVisit(
    uuid: 'v',
    place: 'Superette Nour',
    city: 'Blida',
    scanned: 40,
    startedAt: DateTime(2027, 1, 10, 9),
  );
  final desk = ScanDesk(
    lastSync: DateTime(2027, 1, 10, 9),
    categories: categories,
  );
  final ready = ScanState(desk: desk);

  late MockScanBloc scan;
  late MockCatalogSyncBloc sync;
  late StreamController<ScanState> states;
  late StreamController<CatalogSyncState> syncStates;

  setUpAll(registerFallbacks);

  setUp(() {
    scan = MockScanBloc();
    sync = MockCatalogSyncBloc();
    states = StreamController<ScanState>.broadcast();
    syncStates = StreamController<CatalogSyncState>.broadcast();
    addTearDown(states.close);
    addTearDown(syncStates.close);
  });

  Future<void> open(
    WidgetTester tester, {
    ScanState? state,
    CatalogSyncState syncState = const CatalogSyncState(),
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    whenListen(scan, states.stream, initialState: state ?? ready);
    whenListen(sync, syncStates.stream, initialState: syncState);
    await pumpPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<ScanBloc>.value(value: scan),
          BlocProvider<CatalogSyncBloc>.value(value: sync),
        ],
        child: const ScanScreen(),
      ),
      locale: locale,
      themeMode: themeMode,
      settle: settle,
    );
  }

  /// The page with a product in front of it.
  Future<void> show(
    WidgetTester tester,
    FoundProduct found, {
    String barcode = barcode,
    int? categoryId,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => open(
    tester,
    state: ScanState(
      desk: desk,
      card: ScanCard(barcode, found),
      categoryId: categoryId,
    ),
    locale: locale,
    themeMode: themeMode,
  );

  const photographed = CatalogProduct(
    id: 813,
    status: ProductStatus.imported,
    name: 'Cola',
    unit: SaleUnit.piece,
    barcode: barcode,
    imageUrl: 'http://test.local/storage/catalog/off/$barcode.jpg',
    storeCategoryId: 12,
  );

  /// Its photo has come from the server.
  Future<void> seePhoto(WidgetTester tester) async {
    final picture = await tester.runAsync(() => createTestImage());
    PaintingBinding.instance.imageCache.putIfAbsent(
      NetworkImage(photographed.imageUrl!),
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture!)),
      ),
    );
  }

  /// What the page asked the scan for since the last time.
  List<Object?> asked() =>
      verify(() => scan.add(captureAny())).captured..remove(openEvent);

  /// The labels of the buttons on the card, in order.
  List<String?> buttons(WidgetTester tester) => [
    for (final button in tester.widgetList<ButtonStyleButton>(
      find.descendant(
        of: find.byType(Card),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    ))
      (button.child! as Text).data,
  ];

  /// The camera held on a barcode for two pictures.
  Future<void> seeing(WidgetTester tester, String digits) async {
    for (var i = 0; i < 2; i++) {
      scanner.sees([(digits, BarcodeFormat.ean13, 640)]);
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('opens on the phone\'s catalog, and sends and reads what it can, '
      'on each return too', (tester) async {
    await open(tester);
    expect(verify(() => scan.add(captureAny())).captured, [openEvent]);
    expect(
      verify(() => sync.add(captureAny())).captured,
      [const SyncCatalogEvent()],
    );
    expect(scanner.isRunning, isTrue);
    expect(find.text(en.pointAtBarcode), findsOneWidget);

    leaveAndComeBack(tester);
    await tester.pumpAndSettle();
    expect(
      verify(() => sync.add(captureAny())).captured,
      [const SyncCatalogEvent()],
    );
  });

  testWidgets('a phone whose storage cannot be read says so, and tries '
      'again', (tester) async {
    await open(tester, state: const ScanState(), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    states.add(const ScanState(hasFailed: true));
    await tester.pumpAndSettle();
    expect(find.text(en.notKeptOnPhone), findsWidgets);

    clearInteractions(scan);
    await tester.tap(find.text(en.retry));
    expect(verify(() => scan.add(captureAny())).captured, [openEvent]);
  });

  group('before the first download', () {
    const empty = ScanState(desk: ScanDesk());

    testWidgets('asks for it, without the camera', (tester) async {
      await open(tester, state: empty);
      expect(find.text(en.downloadCatalogFirst), findsOneWidget);
      expect(scanner.starts, 0);

      clearInteractions(sync);
      await tester.tap(find.text(en.download));
      expect(
        verify(() => sync.add(captureAny())).captured,
        [const SyncCatalogEvent(isAsked: true)],
      );
    });

    testWidgets('counts what it receives, then opens the camera', (
      tester,
    ) async {
      await open(
        tester,
        state: empty,
        syncState: const CatalogSyncState(isBusy: true, downloaded: 12000),
        settle: false,
      );
      expect(find.text(en.productsReceived(12000)), findsOneWidget);
      expect(find.text(en.download), findsNothing);

      clearInteractions(scan);
      syncStates.add(CatalogSyncState(lastSync: desk.lastSync));
      await tester.pump();
      expect(verify(() => scan.add(captureAny())).captured, [openEvent]);
      states.add(ready);
      await tester.pumpAndSettle();
      expect(scanner.isRunning, isTrue);
    });

    testWidgets('says why it stopped', (tester) async {
      await open(
        tester,
        state: empty,
        syncState: const CatalogSyncState(problem: SyncProblem.offline),
      );
      expect(find.text(en.noInternetConnection), findsOneWidget);
      expect(find.text(en.download), findsOneWidget);
    });
  });

  testWidgets('looks for the barcode in front of the camera', (tester) async {
    await open(tester);
    clearInteractions(scan);
    await seeing(tester, barcode);
    expect(asked(), [const CodeReadEvent(barcode)]);
  });

  testWidgets('the digits may be typed: wrong ones are said so', (
    tester,
  ) async {
    await open(tester);
    clearInteractions(scan);
    await tester.tap(find.byTooltip(en.typeDigits));
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);

    await tester.enterText(find.byType(TextField), '6134318001611');
    await tester.tap(find.text(en.search));
    await tester.pumpAndSettle();
    expect(find.text(en.barcodeNotRight), findsOneWidget);
    verifyNever(() => scan.add(any()));

    await tester.enterText(find.byType(TextField), '0054000000034');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(asked(), [const CodeReadEvent('054000000034')]);
  });

  group('a product nobody has verified', () {
    testWidgets('is compared with what the phone says, then one tap is '
        'enough', (tester) async {
      await show(tester, const FoundProduct(product: cola));
      for (final text in [
        barcode,
        en.productNotVerified,
        'Cola',
        'Amazone · 1 L',
        'Drinks',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(buttons(tester), [
        en.itIsRight,
        en.correctProduct,
        en.finishLater,
        en.skipProduct,
      ]);

      clearInteractions(scan);
      // The neighbour on the shelf does not take its place
      await seeing(tester, '6130012345678');
      await tester.tap(find.text(en.itIsRight));
      await tester.tap(find.text(en.finishLater));
      await tester.tap(find.text(en.skipProduct));
      expect(asked(), const [
        ConfirmProductEvent(),
        FinishLaterEvent(),
        CloseCardEvent(),
      ]);
    });

    testWidgets('with a photo from Open Food Facts: it is shown large, to keep '
        'or to take again', (tester) async {
      // Without internet nobody can say that it is good
      await show(tester, const FoundProduct(product: photographed));
      clearInteractions(scan);
      await tester.tap(find.text(en.itIsRight));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.text(en.isPhotoRight), findsNothing);
      expect(asked(), const [ConfirmProductEvent(takesPhoto: true)]);

      await seePhoto(tester);
      clearInteractions(scan);

      // Beside the question, nothing is said yet
      await tester.tap(find.text(en.itIsRight));
      await tester.pumpAndSettle();
      expect(find.text(en.isPhotoRight), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      verifyNever(() => scan.add(any()));

      for (final (answer, takesPhoto) in [
        (en.keepPhoto, false),
        (en.newPhoto, true),
      ]) {
        clearInteractions(scan);
        await tester.tap(find.text(en.itIsRight));
        await tester.pumpAndSettle();
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
        expect(find.text(en.isPhotoRight), findsNothing);
        expect(asked(), [ConfirmProductEvent(takesPhoto: takesPhoto)]);
      }
    });

    testWidgets('says what it lacks', (tester) async {
      await show(
        tester,
        const FoundProduct(
          product: CatalogProduct(
            id: 1,
            status: ProductStatus.toFinish,
            name: '',
            unit: SaleUnit.piece,
            barcode: barcode,
          ),
        ),
      );
      expect(find.text(en.productToFinish), findsOneWidget);
      expect(find.text(en.withoutName), findsOneWidget);
      expect(
        find.text('${en.withoutBrand} · ${en.withoutSize}'),
        findsOneWidget,
      );
      // (nothing to say yes to, and it is put aside already)
      expect(buttons(tester), [en.correctProduct, en.skipProduct]);
    });

    testWidgets('without a category asks for one, the last one used '
        'proposed', (tester) async {
      const product = CatalogProduct(
        id: 5,
        status: ProductStatus.imported,
        name: 'Lait Candia',
        unit: SaleUnit.piece,
        barcode: barcode,
      );
      await show(tester, const FoundProduct(product: product));
      clearInteractions(scan);
      await tester.tap(find.text(en.itIsRight));
      await tester.pumpAndSettle();
      expect(find.text(en.storeCategoryRequired), findsOneWidget);
      verifyNever(() => scan.add(any()));

      await tester.tap(find.byKey(const ValueKey('scan.category')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Milk').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.itIsRight));
      expect(asked(), const [ConfirmProductEvent(categoryId: 13)]);

      // The next one, on the same shelf
      states.add(
        ScanState(
          desk: desk,
          categoryId: 13,
          card: const ScanCard('6130012345678', FoundProduct(product: product)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.itIsRight));
      expect(asked(), const [ConfirmProductEvent(categoryId: 13)]);
    });

    testWidgets('is corrected in its form', (tester) async {
      final waiting = File('${testTempFolder.path}/waiting.jpg')
        ..writeAsBytesSync(pictureBytes(1024));
      await show(tester, FoundProduct(product: cola, photo: waiting));
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<FileImage>().having((it) => it.file.path, 'path', waiting.path),
      );
      await tester.tap(find.text(en.correctProduct));
      await tester.pumpAndSettle();

      final form = tester.widget<ShopProductScreen>(
        find.byType(ShopProductScreen),
      );
      expect(form.product, cola);
      expect(form.photo, waiting);
      expect(scanner.isRunning, isFalse);
    });
  });

  testWidgets('one that is not in the catalog is added, or put '
      'aside', (tester) async {
    await show(tester, const FoundProduct());
    expect(find.text(en.notInCatalog), findsOneWidget);
    expect(buttons(tester), [
      en.addToCatalog,
      en.finishLater,
      en.skipProduct,
    ]);

    await tester.tap(find.text(en.addToCatalog));
    await tester.pumpAndSettle();
    final form = tester.widget<ShopProductScreen>(
      find.byType(ShopProductScreen),
    );
    expect(form.product, isNull);
    expect(form.barcode, barcode);
  });

  testWidgets('a shop\'s own code is not kept: the product is added without '
      'it', (tester) async {
    await show(tester, const FoundProduct(), barcode: '2000000000015');
    expect(find.text(en.shopOwnCode), findsOneWidget);
    expect(buttons(tester), [en.addWithoutBarcode, en.skipProduct]);

    await tester.tap(find.text(en.addWithoutBarcode));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ShopProductScreen>(find.byType(ShopProductScreen)).barcode,
      isEmpty,
    );
  });

  for (final (name, found, says) in [
    (
      'a verified product',
      FoundProduct(
        product: CatalogProduct(
          id: 1,
          name: 'Cola',
          unit: SaleUnit.piece,
          barcode: barcode,
          verifiedAt: DateTime(2027, 1, 12),
        ),
      ),
      en.verifiedOn('Jan 12, 2027'),
    ),
    (
      'one checked already',
      FoundProduct(product: cola, checkedAt: DateTime(2027, 1, 10, 9)),
      en.alreadyChecked,
    ),
    (
      'one taken off the catalog',
      const FoundProduct(
        product: CatalogProduct(
          id: 1,
          status: ProductStatus.removed,
          name: 'Cola',
          unit: SaleUnit.piece,
          barcode: barcode,
        ),
      ),
      en.productRemoved,
    ),
  ]) {
    testWidgets('$name asks for nothing: the next one is read, and it may '
        'still be corrected', (tester) async {
      await show(tester, found);
      expect(find.text(says), findsOneWidget);
      expect(buttons(tester), [en.correctProduct]);

      clearInteractions(scan);
      await seeing(tester, '6130012345678');
      expect(asked(), [const CodeReadEvent('6130012345678')]);
    });
  }

  group('after an answer', () {
    final kept = ScanState(
      desk: desk,
      kept: const KeptCheck(uuid: 'a', label: 'Cola Amazone 1 L'),
    );

    testWidgets('the page says what was kept, and is ready for the next '
        'one', (tester) async {
      await show(tester, const FoundProduct(product: cola));
      states.add(kept);
      await tester.pumpAndSettle();

      expect(find.text('Cola Amazone 1 L'), findsOneWidget);
      expect(find.byType(Card), findsNothing);
      expect(scanner.isRunning, isTrue);
    });

    for (final isTaken in [true, false]) {
      testWidgets('its photo is taken, ${isTaken ? 'framed' : 'or not'}, '
          'without leaving the page', (tester) async {
        await show(tester, const FoundProduct(product: cola));
        clearInteractions(scan);
        imagePicker.givesPhoto = isTaken;
        final awaiting = kept.copyWith(photoOf: () => 'a');
        when(() => scan.state).thenReturn(awaiting);
        states.add(awaiting);
        await tester.pump();
        await tester.pump();
        expect(scanner.isRunning, isFalse);
        expect(await tester.binding.handlePopRoute(), isTrue);
        await settleFiles(tester);

        expect(find.byType(ScanScreen), findsOneWidget);
        expect(imagePicker.sources, [ImageSource.camera]);
        final photo = (asked().single! as PhotoTakenEvent).photo;
        expect(photo?.path, imageCropper.cropped.firstOrNull);
        expect(photo == null, !isTaken);

        states.add(kept);
        await tester.pumpAndSettle();
        expect(scanner.isRunning, isTrue);
      });
    }

    testWidgets('a phone that is full says so', (tester) async {
      await show(tester, const FoundProduct(product: cola));
      states.add(kept.copyWith(hasFailed: true));
      await tester.pumpAndSettle();
      expect(find.text(en.notKeptOnPhone), findsOneWidget);
    });

    testWidgets('a phone that is full is said once, by the form over the '
        'page', (tester) async {
      await show(tester, const FoundProduct(product: cola));
      await tester.tap(find.text(en.correctProduct));
      await tester.pumpAndSettle();
      states.add(kept.copyWith(hasFailed: true));
      await tester.pumpAndSettle();
      expect(find.text(en.notKeptOnPhone), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(en.notKeptOnPhone), findsNothing);
    });
  });

  group('the visit', () {
    testWidgets('may be started, and is never required', (tester) async {
      await open(tester);
      await tester.tap(find.text(en.startVisit));
      await tester.pumpAndSettle();
      expect(scanner.isRunning, isFalse);
      final sheet = tester.widget<VisitSheet>(find.byType(VisitSheet));
      expect(sheet.visit, isNull);

      clearInteractions(scan);
      Navigator.of(tester.element(find.byType(VisitSheet))).pop(visit);
      await tester.pumpAndSettle();
      expect(asked(), [SaveVisitEvent(visit)]);
      expect(scanner.isRunning, isTrue);
    });

    testWidgets('that goes on says where, and what was checked '
        'there', (tester) async {
      const summary = VisitSummary(results: {CheckResult.confirmed: 34});
      await open(
        tester,
        state: ScanState(
          desk: ScanDesk(
            lastSync: desk.lastSync,
            categories: categories,
            visit: visit,
            summary: summary,
          ),
        ),
      );
      expect(find.text(en.productsChecked(34)), findsOneWidget);
      await tester.tap(find.text('Superette Nour · Blida'));
      await tester.pumpAndSettle();
      final sheet = tester.widget<VisitSheet>(find.byType(VisitSheet));
      expect(sheet.visit, visit);
      expect(sheet.summary, summary);

      clearInteractions(scan);
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(find.byType(VisitSheet), findsNothing);
      verifyNever(() => scan.add(any()));
    });
  });

  testWidgets('what is not sent yet is counted, and a tap shows it', (
    tester,
  ) async {
    await open(tester);
    Badge badge() => tester.widget<Badge>(find.byType(Badge));
    expect(badge().isLabelVisible, isFalse);

    clearInteractions(scan);
    syncStates.add(
      const CatalogSyncState(
        outbox: Outbox(
          waiting: 12,
          refused: [RefusedCheck(uuid: 'a', label: 'Cola', reason: 'No')],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(badge().isLabelVisible, isTrue);
    expect(find.text('13'), findsOneWidget);
    // The visit's own count changes with it
    expect(verify(() => scan.add(captureAny())).captured, [openEvent]);

    await tester.tap(find.byTooltip(en.toSend));
    await tester.pumpAndSettle();
    expect(find.byType(ToSendSheet), findsOneWidget);
    expect(scanner.isRunning, isFalse);
  });

  for (final language in ['ar', 'fr', 'en']) {
    for (final (name, barcode, found) in [
      (
        'a product without a category',
        barcode,
        const FoundProduct(
          product: CatalogProduct(
            id: 5,
            status: ProductStatus.imported,
            name: 'Lait Candia',
            unit: SaleUnit.piece,
            barcode: barcode,
          ),
        ),
      ),
      ('one not in the catalog', barcode, const FoundProduct()),
      ('a shop\'s own code', '2000000000015', const FoundProduct()),
    ]) {
      testWidgets('its words are whole in $language, with $name', (
        tester,
      ) async {
        await show(
          tester,
          found,
          barcode: barcode,
          locale: Locale(language),
          themeMode: language == 'fr' ? ThemeMode.dark : ThemeMode.light,
        );
        expectWholeWords(tester);
        expectReadable(tester);
      });
    }

    testWidgets('the question about the photo is whole in $language', (
      tester,
    ) async {
      await seePhoto(tester);
      await show(
        tester,
        const FoundProduct(product: photographed),
        locale: Locale(language),
        themeMode: language == 'fr' ? ThemeMode.dark : ThemeMode.light,
      );
      await tester.tap(find.byType(FilledButton).first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expectWholeWords(tester);
      expectReadable(tester);
    });

    testWidgets('its words are whole in $language before the first '
        'download', (tester) async {
      await open(
        tester,
        state: const ScanState(desk: ScanDesk()),
        syncState: const CatalogSyncState(problem: SyncProblem.signedOut),
        locale: Locale(language),
      );
      expectWholeWords(tester);
      expectReadable(tester);
    });
  }
}

const openEvent = OpenScanEvent();
