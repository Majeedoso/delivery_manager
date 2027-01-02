import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/screens/shop_product_screen.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The product's form in front of the shelf: the office's, filled in with what
/// the scan knows, and quicker. It closes once the phone has the check.
void main() {
  final en = AppLocalizationsEn();
  const barcode = '6130012345678';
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
    unit: SaleUnit.piece,
    barcode: '6134318001610',
    imageUrl: 'http://test.local/storage/catalog/off/6134318001610.jpg',
    storeCategoryId: 12,
    source: 'openfoodfacts',
  );
  const state = ScanState(desk: ScanDesk(categories: categories));

  late MockScanBloc scan;
  late StreamController<ScanState> states;

  setUpAll(registerFallbacks);

  setUp(() {
    scan = MockScanBloc();
    states = StreamController<ScanState>.broadcast();
    addTearDown(states.close);
  });

  Future<void> open(
    WidgetTester tester, {
    CatalogProduct? product,
    String barcode = '',
    File? photo,
    ScanState state = state,
    Locale locale = const Locale('en'),
  }) async {
    whenListen(scan, states.stream, initialState: state);
    await pumpOpener<void>(
      tester,
      (context) => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => BlocProvider<ScanBloc>.value(
            value: scan,
            child: ShopProductScreen(
              product: product,
              barcode: barcode,
              photo: photo,
            ),
          ),
        ),
      ),
      locale: locale,
    );
  }

  Finder field(String name) => find.byKey(ValueKey('catalogProduct.$name'));
  final saving = find.byType(CircularProgressIndicator);

  /// What the form gave, in order.
  List<SaveDraftEvent> given() =>
      verify(() => scan.add(captureAny())).captured.cast<SaveDraftEvent>();

  Future<void> save(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.save));
    await tester.pump();
  }

  /// The question over the page, whose circle turns until it is answered.
  Future<void> sayTwin(WidgetTester tester) async {
    states.add(state.copyWith(twin: cola));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('a new product has the barcode read and the last category: its '
      'name is enough, and Save is in reach', (tester) async {
    await open(
      tester,
      barcode: barcode,
      state: const ScanState(
        desk: ScanDesk(categories: categories),
        categoryId: 13,
      ),
    );
    await tester.enterText(field('name'), 'Lait Candia');
    await save(tester);

    expect(given(), [
      const SaveDraftEvent(
        CatalogDraft(
          name: 'Lait Candia',
          unit: SaleUnit.piece,
          barcode: barcode,
          storeCategoryId: 13,
        ),
      ),
    ]);
  });

  testWidgets('left untouched, it closes without a question', (tester) async {
    await open(tester, barcode: barcode);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ShopProductScreen), findsNothing);
  });

  testWidgets('a product nobody has verified is saved as verified, without its '
      'weight even where a driver\'s load is limited', (tester) async {
    publicSettings.values['weight_limit_enabled'] = true;
    await open(tester, product: cola);
    expect(find.text(en.productNotVerified), findsNothing);
    await tester.enterText(field('brand'), 'Amazone');
    await save(tester);

    expect(given(), [
      const SaveDraftEvent(
        CatalogDraft(
          shown: cola,
          name: 'Cola',
          brand: 'Amazone',
          unit: SaleUnit.piece,
          barcode: '6134318001610',
          storeCategoryId: 12,
        ),
      ),
    ]);
  });

  group('the photo', () {
    final photo = find.byType(Image);

    testWidgets('is taken at once, and may be removed again', (tester) async {
      await open(tester, product: cola);
      expect(find.text(en.remove), findsNothing);

      await tester.tap(photo);
      await settleFiles(tester);
      expect(imagePicker.sources, [ImageSource.camera]);
      expect(find.text(en.remove), findsOneWidget);

      await tester.tap(find.text(en.remove));
      await tester.pumpAndSettle();
      expect(find.text(en.remove), findsNothing);
      await save(tester);
      expect(given().single.draft, CatalogDraft.of(cola));
    });

    testWidgets('that waits on the phone is shown, and is not sent '
        'twice', (tester) async {
      final waiting = File('${testTempFolder.path}/waiting.jpg')
        ..writeAsBytesSync(pictureBytes(1024));
      await open(tester, product: cola, photo: waiting);
      expect(
        tester.widget<Image>(photo).image,
        isA<FileImage>().having((it) => it.file.path, 'path', waiting.path),
      );
      expect(find.text(en.remove), findsNothing);
      await save(tester);
      expect(given().single.draft.photo, isNull);

      states.add(state.copyWith(hasFailed: true));
      await tester.pumpAndSettle();
      await tester.tap(photo);
      await settleFiles(tester);
      await save(tester);
      expect(given().single.draft.photo!.path, imageCropper.cropped.single);
    });
  });

  testWidgets('a second tap on Save does nothing, and it closes once the phone '
      'has it', (tester) async {
    await open(tester, product: cola);
    await save(tester);
    expect(saving, findsOneWidget);
    await tester.tap(find.text(en.save), warnIfMissed: false);
    await tester.pump();
    expect(given(), hasLength(1));

    states.add(
      state.copyWith(kept: const KeptCheck(uuid: 'a', label: 'Cola')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ShopProductScreen), findsNothing);
  });

  testWidgets('a phone that is full says so, and leaves what was '
      'typed', (tester) async {
    await open(tester, product: cola);
    await tester.enterText(field('name'), 'Cola Amazone');
    await save(tester);
    states.add(state.copyWith(hasFailed: true));
    await tester.pumpAndSettle();

    expect(find.text(en.notKeptOnPhone), findsOneWidget);
    expect(saving, findsNothing);
    expect(find.text('Cola Amazone'), findsOneWidget);
  });

  group('a new product that reads as another', () {
    const typed = CatalogDraft(
      name: 'cola',
      unit: SaleUnit.piece,
      barcode: barcode,
      storeCategoryId: 12,
    );

    Future<void> ask(WidgetTester tester) async {
      await open(
        tester,
        barcode: barcode,
        state: const ScanState(
          desk: ScanDesk(categories: categories),
          categoryId: 12,
        ),
      );
      await tester.enterText(field('name'), 'cola');
      await save(tester);
      expect(given(), [const SaveDraftEvent(typed)]);
      await sayTwin(tester);
      expect(find.text(en.twinInCatalog('Cola')), findsOneWidget);
      expect(
        find.text(en.twinBarcodeReplaced('6134318001610')),
        findsOneWidget,
      );
    }

    testWidgets('is that one: it is corrected, its barcode '
        'replaced', (tester) async {
      await ask(tester);
      await tester.tap(find.text(en.sameProduct));
      await tester.pump();

      expect(given(), [SaveDraftEvent(typed.onto(cola))]);
      expect(typed.onto(cola).barcode, barcode);
      expect(saving, findsOneWidget);
    });

    testWidgets('is another one: it is added', (tester) async {
      await ask(tester);
      await tester.tap(find.text(en.anotherProduct));
      await tester.pump();

      expect(given(), [const SaveDraftEvent(typed, isAnother: true)]);
    });

    testWidgets('may be looked at again first', (tester) async {
      await ask(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(saving, findsNothing);
      await save(tester);
      expect(given(), [const SaveDraftEvent(typed)]);
    });
  });

  for (final language in ['ar', 'fr', 'en']) {
    testWidgets('its words are whole in $language, the question '
        'too', (tester) async {
      await open(tester, product: cola, locale: Locale(language));
      expectWholeWords(tester);
      expectReadable(tester);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      await sayTwin(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expectWholeWords(tester);
      expectReadable(tester);
    });
  }
}
