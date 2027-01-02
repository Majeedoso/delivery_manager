import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/screens/catalog_product_screen.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The form that adds a product to the shops' catalog or edits one (the
/// owner's ask, 2026-12-23: "like taking picture or choosing a picture from
/// gallery, and adding the name and barcode"): a photo, a name, a category,
/// among those of a kind of shops, how it is sold and a barcode, typed or
/// scanned (2026-12-27); never a price. Since the plan of 2027-01-02 also its
/// brand, its size, its Arabic name and where it stands.
void main() {
  late MockCatalogBloc catalog;
  late StreamController<CatalogState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  const semolina = CatalogProduct(
    id: 4,
    name: 'Semoule fine',
    unit: SaleUnit.kg,
    barcode: '6130012345678',
    imageUrl: 'http://test.local/storage/catalog/semoule.jpg',
    storeCategoryId: 1,
  );

  /// As one came from Open Food Facts: nobody has compared it yet.
  final cola = CatalogProduct(
    id: 8,
    status: ProductStatus.imported,
    name: 'Cola',
    brand: 'Amazone',
    size: '1 L',
    unit: SaleUnit.piece,
    weightGrams: 1000,
    barcode: '6134318001610',
    imageUrl: 'http://test.local/storage/catalog/off/6134318001610.jpg',
    storeCategoryId: 14,
    source: 'openfoodfacts',
    verifiedAt: DateTime(2027, 1, 12, 9),
  );
  const categories = [
    StoreCategory(
      id: 1,
      nameAr: 'الدقيق والسميد',
      nameFr: 'Farines et semoules',
      nameEn: 'Flour & semolina',
    ),
    StoreCategory(
      id: 14,
      nameAr: 'المعكرونة والأرز والبقوليات',
      nameFr: 'Pâtes, riz et légumes secs',
      nameEn: 'Pasta, rice & pulses',
    ),
  ];

  /// A category of one kind of shops, two of another, and one of all shops.
  const byKind = [
    StoreCategory(
      id: 1,
      nameAr: 'الدقيق والسميد',
      nameFr: 'Farines et semoules',
      nameEn: 'Flour & semolina',
      kindIds: [3],
    ),
    StoreCategory(
      id: 5,
      nameAr: 'اللحم المفروم والمرقاز',
      nameFr: 'Viande hachée et merguez',
      nameEn: 'Minced meat & merguez',
      kindIds: [7],
    ),
    StoreCategory(
      id: 6,
      nameAr: 'التوابل',
      nameFr: 'Épices',
      nameEn: 'Spices',
      kindIds: [3, 7],
    ),
    StoreCategory(id: 8, nameAr: 'أكياس', nameFr: 'Sacs', nameEn: 'Bags'),
  ];
  final kinds = [
    KindModel.fromJson(
      kindJson(id: 3, nameEn: 'Grocery', storeType: 'store'),
    ),
    KindModel.fromJson(
      kindJson(id: 7, nameEn: 'Butchers', storeType: 'store'),
    ),
  ];

  setUpAll(registerFallbacks);

  setUp(() {
    catalog = MockCatalogBloc();
    states = StreamController<CatalogState>.broadcast();
    whenListen(catalog, states.stream, initialState: const CatalogState());
  });

  tearDown(() => states.close());

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    RouteLog? routes,
    CatalogProduct? product,
    List<StoreCategory> categories = categories,
    List<Kind> kinds = const [],
    int? kindId,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) => pumpOpener<Object?>(
    tester,
    (context) => Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => BlocProvider<CatalogBloc>.value(
          value: catalog,
          child: CatalogProductScreen(
            product: product,
            categories: categories,
            kinds: kinds,
            kindId: kindId,
          ),
        ),
      ),
    ),
    locale: locale,
    themeMode: themeMode,
    routes: routes,
  );

  final name = find.byKey(const ValueKey('catalogProduct.name'));
  final barcode = find.byKey(const ValueKey('catalogProduct.barcode'));
  final weight = find.byKey(const ValueKey('catalogProduct.weight'));
  final brand = find.byKey(const ValueKey('catalogProduct.brand'));
  final size = find.byKey(const ValueKey('catalogProduct.size'));
  final nameAr = find.byKey(const ValueKey('catalogProduct.nameAr'));

  Future<void> tapText(WidgetTester tester, String text) async {
    // What was just typed scrolls into sight first
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester, String list) async {
    final field = find.byKey(ValueKey('catalogProduct.$list'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    await tester.pumpAndSettle();
  }

  /// Chooses [name] in the [list] of the categories, or of the kinds.
  Future<void> choose(WidgetTester tester, String list, String name) async {
    await openList(tester, list);
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Future<void> chooseCategory(WidgetTester tester, String name) =>
      choose(tester, 'category', name);

  /// The product the form sent.
  CatalogDraft sent() =>
      (verify(() => catalog.add(captureAny())).captured.single
              as SaveCatalogProductEvent)
          .draft;

  Future<void> pick(WidgetTester tester, String from) async {
    await tapText(tester, en.selectImage);
    await tester.tap(find.text(from));
    await settleFiles(tester);
  }

  group('a new product', () {
    testWidgets('a name and a category are enough', (tester) async {
      await open(tester);
      expect(find.text(en.addProduct), findsOneWidget);

      await tester.enterText(name, ' Levure ');
      await chooseCategory(tester, 'Pasta, rice & pulses');
      await tapText(tester, en.save);

      expect(
        sent(),
        const CatalogDraft(
          name: 'Levure',
          unit: SaleUnit.piece,
          storeCategoryId: 14,
        ),
      );
    });

    testWidgets('by the piece, with what it weighs: asked for once a driver\'s '
        'load is limited', (tester) async {
      publicSettings.values['weight_limit_enabled'] = true;
      await open(tester);
      await tester.enterText(name, 'Levure');
      await chooseCategory(tester, 'Pasta, rice & pulses');
      await tapText(tester, en.save);
      expect(find.text(en.itemWeightInvalid(100)), findsOneWidget);
      verifyNever(() => catalog.add(any()));

      await tester.enterText(weight, '500');
      await tapText(tester, en.save);
      expect(sent().weightGrams, 500);

      // The owner's ask, 2027-01-01
      await tapText(tester, en.kilogramsAbbr);
      await tester.enterText(weight, '5');
      await tapText(tester, en.save);
      expect(sent().weightGrams, 5000);

      // Each shop chooses the portion of one sold by weight
      await tapText(tester, en.soldByWeight);
      expect(weight, findsNothing);
      await tapText(tester, en.save);
      expect(sent().weightGrams, isNull);
    });

    testWidgets('sold by weight, with its barcode: digits only', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(name, 'Semoule');
      await chooseCategory(tester, 'Flour & semolina');
      await tapText(tester, en.soldByWeight);
      await tester.enterText(barcode, '6 130012 345678');
      await tapText(tester, en.save);

      expect(
        sent(),
        const CatalogDraft(
          name: 'Semoule',
          unit: SaleUnit.kg,
          barcode: '6130012345678',
          storeCategoryId: 1,
        ),
      );
    });

    testWidgets('without a name or a category nothing is sent, and it says '
        'so', (tester) async {
      await open(tester);
      await tester.enterText(name, '  ');
      await tapText(tester, en.save);

      expect(find.text(en.productNameRequired), findsOneWidget);
      expect(find.text(en.storeCategoryRequired), findsOneWidget);
      verifyNever(() => catalog.add(any()));
    });
  });

  group('the kind of shops', () {
    testWidgets('no category names one: there is nothing to choose', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(en.kindOfStore), findsNothing);
    });

    testWidgets('comes before the category, on the one the list was filtered '
        'by: its categories and those of all shops', (tester) async {
      await open(tester, categories: byKind, kinds: kinds, kindId: 7);
      expect(find.text('Butchers'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(en.kindOfStore)).dy,
        lessThan(tester.getTopLeft(find.text(en.storeCategory)).dy),
      );

      await openList(tester, 'category');
      for (final name in ['Minced meat & merguez', 'Spices', 'Bags']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('Flour & semolina'), findsNothing);
    });

    testWidgets('changed, it takes away a category it does not have, and asks '
        'for another', (tester) async {
      await open(tester, categories: byKind, kinds: kinds);
      expect(find.text(en.allKinds), findsOneWidget);
      await tester.enterText(name, 'Merguez');
      await chooseCategory(tester, 'Spices');
      await choose(tester, 'kind', 'Butchers');
      expect(find.text('Spices'), findsOneWidget, reason: 'both use it');

      await chooseCategory(tester, 'Minced meat & merguez');
      await choose(tester, 'kind', 'Grocery');
      expect(find.text('Minced meat & merguez'), findsNothing);
      await tapText(tester, en.save);
      expect(find.text(en.storeCategoryRequired), findsOneWidget);

      await choose(tester, 'kind', en.allKinds);
      await chooseCategory(tester, 'Minced meat & merguez');
      await tapText(tester, en.save);
      expect(sent().storeCategoryId, 5);
    });

    testWidgets('of a product whose category is of another kind: all of them, '
        'and nothing to save', (tester) async {
      final closed = await open(
        tester,
        product: semolina,
        categories: byKind,
        kinds: kinds,
        kindId: 7,
      );
      expect(find.text(en.allKinds), findsOneWidget);
      expect(find.text('Flour & semolina'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });

    testWidgets('and the category are searched, whatever the accents and the '
        'capitals', (tester) async {
      Future<void> search(String list, String words) async {
        await openList(tester, list);
        await tester.enterText(
          find.byKey(ValueKey('catalogProduct.$list.search')),
          words,
        );
        await tester.pumpAndSettle();
      }

      await open(
        tester,
        categories: byKind,
        kinds: kinds,
        locale: const Locale('fr'),
      );
      await search('category', 'EPI');
      expect(find.text('Sacs'), findsNothing);
      await tester.tap(find.text('Épices'));
      await tester.pumpAndSettle();
      expect(find.text('Épices'), findsOneWidget);
    });
  });

  testWidgets('the barcode scanned by the camera is written in its field', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('delivery/barcode'),
      (_) async => '6130012345678',
    );
    await open(tester);
    await tester.enterText(barcode, '12');
    final camera = find.byTooltip(en.scanBarcode);
    await tester.ensureVisible(camera);
    await tester.pumpAndSettle();
    await tester.tap(camera);
    await tester.pumpAndSettle();

    await tester.enterText(name, 'Levure');
    await chooseCategory(tester, 'Flour & semolina');
    await tapText(tester, en.save);
    expect(sent().barcode, '6130012345678');
  });

  testWidgets('a barcode mistyped, or one a shop prints for itself, is not '
      'sent, and it says why', (tester) async {
    await open(tester);
    await tester.enterText(name, 'Levure');
    await chooseCategory(tester, 'Flour & semolina');
    for (final (typed, why) in [
      ('6130012345676', en.barcodeNotRight),
      ('613', en.barcodeNotRight),
      ('2000000000015', en.barcodeOfOneShop),
    ]) {
      await tester.enterText(barcode, typed);
      await tapText(tester, en.save);
      expect(find.text(why), findsOneWidget, reason: typed);
    }
    verifyNever(() => catalog.add(any()));

    // A short one of America is kept whole
    await tester.enterText(barcode, '06543217');
    await tapText(tester, en.save);
    expect(sent().barcode, '065100004327');
  });

  group('what the package says', () {
    testWidgets('the brand, the size and the Arabic name are sent, and the '
        'line customers will read is shown', (tester) async {
      await open(tester);
      await tester.enterText(name, 'Cola');
      await tester.enterText(brand, ' Amazone ');
      await tester.enterText(size, '1l');
      await tester.enterText(nameAr, 'كولا');
      await tester.pump();
      expect(
        find.text(en.customersWillRead('Cola Amazone 1 L')),
        findsOneWidget,
      );
      await chooseCategory(tester, 'Pasta, rice & pulses');
      await tapText(tester, en.save);

      expect(
        sent(),
        const CatalogDraft(
          name: 'Cola',
          brand: 'Amazone',
          size: '1 L',
          nameAr: 'كولا',
          unit: SaleUnit.piece,
          weightGrams: 1000,
          storeCategoryId: 14,
        ),
      );
    });

    testWidgets('the size fills in the weight, until another one is typed', (
      tester,
    ) async {
      await open(tester, product: cola);
      await tester.enterText(size, '6 x 33 cl');
      await tapText(tester, en.save);
      expect(sent().weightGrams, 1980);

      await tester.enterText(weight, '2.1');
      await tester.enterText(size, '2 L');
      await tapText(tester, en.save);
      final draft = sent();
      expect((draft.size, draft.weightGrams), ('2 L', 2100));
    });

    testWidgets('under what was changed, it says what was there before', (
      tester,
    ) async {
      await open(tester, product: cola);
      expect(find.textContaining('Before'), findsNothing);

      await tester.enterText(name, 'Cola zéro');
      await tester.enterText(brand, '');
      await tester.enterText(size, '2 L');
      await tester.enterText(barcode, '');
      await tester.enterText(nameAr, 'كولا');
      await chooseCategory(tester, 'Flour & semolina');
      for (final before in [
        'Cola',
        'Amazone',
        '1 L',
        'Pasta, rice & pulses',
        '1 kg',
        '6134318001610',
      ]) {
        expect(find.text(en.valueBefore(before)), findsOneWidget);
      }
      expect(find.textContaining('Before'), findsNWidgets(6));
    });
  });

  group('where it stands', () {
    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

    List<String> offered(WidgetTester tester) => [
      for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
        (chip.label as Text).data!,
    ];

    String chosen(WidgetTester tester) => [
      for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
        if (chip.selected) (chip.label as Text).data!,
    ].single;

    testWidgets('a new one is verified at once, or to be finished', (
      tester,
    ) async {
      await open(tester);

      expect(offered(tester), [en.productVerified, en.productToFinish]);
      expect(chosen(tester), en.productVerified);
    });

    testWidgets('one nobody has compared stays so, until the manager says '
        'otherwise', (tester) async {
      await open(tester, product: cola);
      expect(offered(tester), [
        en.productNotVerified,
        en.productVerified,
        en.productToFinish,
        en.productRemoved,
      ]);
      await tester.enterText(name, 'Cola zéro');
      await tapText(tester, en.save);
      expect(sent().status, ProductStatus.imported);

      await tapText(tester, en.productVerified);
      await tapText(tester, en.save);
      expect(sent().status, ProductStatus.verified);
    });

    testWidgets('one to finish is opened to be verified, and left at once '
        'untouched', (tester) async {
      final closed = await open(
        tester,
        product: const CatalogProduct(
          id: 9,
          status: ProductStatus.toFinish,
          name: '',
          unit: SaleUnit.piece,
          barcode: '6134318001610',
        ),
      );
      expect(chosen(tester), en.productVerified);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });

    testWidgets('put aside, its barcode is enough: no name, no category, no '
        'weight', (tester) async {
      publicSettings.values['weight_limit_enabled'] = true;
      await open(tester);
      await tapText(tester, en.productToFinish);
      await tapText(tester, en.save);
      expect(find.text(en.productNameRequired), findsOneWidget);
      verifyNever(() => catalog.add(any()));

      await tester.enterText(barcode, '6134318001610');
      await tapText(tester, en.save);
      expect(
        sent(),
        const CatalogDraft(
          status: ProductStatus.toFinish,
          name: '',
          unit: SaleUnit.piece,
          barcode: '6134318001610',
        ),
      );
    });

    testWidgets('taken off, it asks why', (tester) async {
      await open(tester, product: semolina);
      expect(chip(en.removalNotSold), findsNothing);
      await tapText(tester, en.productRemoved);
      await tapText(tester, en.save);
      expect(find.text(en.removalRequired), findsOneWidget);
      verifyNever(() => catalog.add(any()));

      await tapText(tester, en.removalNotSold);
      await tapText(tester, en.save);
      final draft = sent();
      expect(
        (draft.status, draft.removal),
        (ProductStatus.removed, ProductRemoval.notSold),
      );

      // Kept after all: the reason goes too
      await tapText(tester, en.productVerified);
      await tapText(tester, en.save);
      expect(sent().removal, isNull);
    });

    testWidgets('one already taken off is corrected without saying why again', (
      tester,
    ) async {
      await open(
        tester,
        product: const CatalogProduct(
          id: 9,
          status: ProductStatus.removed,
          name: 'Levure',
          unit: SaleUnit.piece,
        ),
      );
      expect(chip(en.removalNotSold), findsNothing);
      await tester.enterText(name, 'Levure sèche');
      await tapText(tester, en.save);

      expect(sent().status, ProductStatus.removed);
    });

    testWidgets('where it comes from, and when it was verified', (
      tester,
    ) async {
      await open(tester, product: cola);

      expect(
        find.text(en.productSource('Open Food Facts')),
        findsOneWidget,
      );
      expect(find.text(en.verifiedOn('Jan 12, 2027')), findsOneWidget);
      expect(find.text(en.officePhotoOnly), findsOneWidget);

      // Ours now
      await tester.ensureVisible(find.text(en.remove));
      await tapText(tester, en.remove);
      expect(find.text(en.officePhotoOnly), findsNothing);
    });

    testWidgets('a product typed here says no source', (tester) async {
      await open(tester, product: semolina);

      expect(find.textContaining('Source'), findsNothing);
      expect(find.textContaining('Verified on'), findsNothing);
      expect(find.text(en.officePhotoOnly), findsNothing);
    });
  });

  testWidgets('its history is one tap away', (tester) async {
    final routes = RouteLog();
    await open(tester, product: cola, categories: categories, routes: routes);

    await tester.tap(find.byTooltip(en.productHistory));
    await tester.pumpAndSettle();
    expect(routes.last.name, AppRoutes.catalogChecks);
    expect(routes.last.arguments, (
      query: const ChecksQuery(productId: 8),
      of: 'Cola Amazone 1 L',
    ));
  });

  testWidgets('a new product has no history yet', (tester) async {
    await open(tester, categories: categories);
    expect(find.text(en.addProduct), findsOneWidget);
    expect(find.byTooltip(en.productHistory), findsNothing);
  });

  testWidgets('what stops the product from being saved is brought into sight', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, en.save);

    expect(find.text(en.productNameRequired).hitTestable(), findsOneWidget);
  });

  group('the photo', () {
    for (final (label, source) in [
      (en.takePhoto, ImageSource.camera),
      (en.chooseFromGallery, ImageSource.gallery),
    ]) {
      testWidgets('$label: framed square, light, and sent with the product', (
        tester,
      ) async {
        await open(tester);
        await pick(tester, label);

        expect(imagePicker.sources, [source]);
        expect(imageCropper.cropped, hasLength(1));
        expect(
          imageCropper.aspectRatio,
          const CropAspectRatio(ratioX: 1, ratioY: 1),
        );
        expect(imageCropper.maxSize, (600, 600));
        expect(find.byType(Image), findsOneWidget);

        await tester.enterText(name, 'Levure');
        await chooseCategory(tester, 'Flour & semolina');
        await tapText(tester, en.save);
        final draft = sent();
        expect(draft.photo!.path, imageCropper.cropped.single);
        expect(draft.withoutPhoto, isFalse);
      });
    }

    testWidgets('a manager who backs out keeps what was there', (tester) async {
      await open(tester);

      imagePicker.givesPhoto = false;
      await pick(tester, en.takePhoto);
      expect(imageCropper.cropped, isEmpty);

      imagePicker.givesPhoto = true;
      imageCropper.cancels = true;
      await pick(tester, en.takePhoto);
      expect(imageCropper.cropped, hasLength(1));
      expect(find.text(en.selectImage), findsOneWidget);
      expect(find.text(en.photoNotPicked), findsNothing);
    });

    testWidgets('a camera refused is said, in the app\'s words', (
      tester,
    ) async {
      imagePicker.error = PlatformException(code: 'camera_access_denied');
      await open(tester);
      await pick(tester, en.takePhoto);

      expect(find.text(en.photoNotPicked), findsOneWidget);
    });

    testWidgets('of a product: changed by a tap on it, or removed', (
      tester,
    ) async {
      await open(tester, product: semolina);
      expect(find.text(en.selectImage), findsNothing);
      expect(find.text(en.remove), findsOneWidget);

      await tapText(tester, en.remove);
      expect(find.text(en.selectImage), findsOneWidget);
      expect(find.text(en.remove), findsNothing);
      await tapText(tester, en.save);
      expect(sent().withoutPhoto, isTrue);

      // Another one taken after all
      await pick(tester, en.takePhoto);
      expect(find.text(en.remove), findsOneWidget);
      await tapText(tester, en.save);
      final draft = sent();
      expect(draft.withoutPhoto, isFalse);
      expect(draft.photo, isNotNull);
    });

    testWidgets('taken then removed, a new product has none', (tester) async {
      await open(tester);
      await pick(tester, en.takePhoto);
      await tapText(tester, en.remove);
      await tester.enterText(name, 'Levure');
      await chooseCategory(tester, 'Flour & semolina');
      await tapText(tester, en.save);

      expect(
        sent(),
        const CatalogDraft(
          name: 'Levure',
          unit: SaleUnit.piece,
          storeCategoryId: 1,
        ),
      );
    });
  });

  group('a product of the catalog', () {
    testWidgets('opens filled in, and is saved under its own id', (
      tester,
    ) async {
      await open(tester, product: semolina);
      expect(find.text(en.editProduct), findsOneWidget);
      expect(find.text('Semoule fine'), findsOneWidget);
      expect(find.text('6130012345678'), findsOneWidget);

      await tester.enterText(name, 'Semoule extra');
      await tester.enterText(barcode, '');
      await tapText(tester, en.save);

      expect(
        sent(),
        const CatalogDraft(
          shown: semolina,
          name: 'Semoule extra',
          unit: SaleUnit.kg,
          storeCategoryId: 1,
        ),
      );
    });

    testWidgets('by the piece opens with its weight, and is left at once '
        'untouched', (tester) async {
      const yeast = CatalogProduct(
        id: 5,
        name: 'Levure',
        unit: SaleUnit.piece,
        weightGrams: 500,
        storeCategoryId: 1,
      );
      final closed = await open(tester, product: yeast);
      expect(find.text('500'), findsOneWidget);
      await tester.enterText(weight, '480');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(en.unsavedChanges), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.enterText(weight, '500');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
    });

    testWidgets('one without a category yet is given one', (tester) async {
      await open(
        tester,
        product: const CatalogProduct(
          id: 9,
          name: 'Riz',
          unit: SaleUnit.kg,
        ),
      );
      await tapText(tester, en.save);
      expect(find.text(en.storeCategoryRequired), findsOneWidget);
      verifyNever(() => catalog.add(any()));

      await chooseCategory(tester, 'Pasta, rice & pulses');
      await tapText(tester, en.save);
      expect(sent().storeCategoryId, 14);
    });

    testWidgets('of a category added by someone else since: it is chosen '
        'again', (tester) async {
      await open(
        tester,
        product: const CatalogProduct(
          id: 9,
          name: 'Riz',
          unit: SaleUnit.kg,
          storeCategoryId: 99,
        ),
      );
      await tapText(tester, en.save);

      expect(find.text(en.storeCategoryRequired), findsOneWidget);
    });
  });

  group('the answer', () {
    testWidgets('while it is sent, nothing can be tapped', (tester) async {
      await open(tester);
      await tester.enterText(name, 'Levure');
      states.add(const CatalogState(isSaving: true));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.save), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => catalog.add(any()));
    });

    testWidgets('saved, the form closes with the product and says so', (
      tester,
    ) async {
      final closed = await open(tester);
      states.add(const CatalogState(saved: semolina));
      await tester.pumpAndSettle();

      expect(await closed, semolina);
      expect(find.byType(CatalogProductScreen), findsNothing);
      expect(find.text(en.productSaved), findsOneWidget);
    });

    testWidgets('refused, it stays with what was typed and says why', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(name, 'Levure');
      states.add(const CatalogState(actionFailure: 'Code-barres déjà pris'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Code-barres déjà pris'), findsOneWidget);
      expect(find.text('Levure'), findsOneWidget);
    });

    testWidgets('refused then left: the page is told to read its list again, '
        'since someone else may have changed the product', (tester) async {
      final closed = await open(tester, product: semolina);
      await tester.enterText(name, 'Semoule extra');
      states.add(const CatalogState(actionFailure: 'Ouvrez-le à nouveau'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();

      expect(find.byType(CatalogProductScreen), findsNothing);
      expect(await closed, isTrue);
    });
  });

  group('leaving', () {
    Future<void> goBack(WidgetTester tester) async {
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    testWidgets('untouched, it closes at once', (tester) async {
      final closed = await open(tester, product: semolina);
      await goBack(tester);

      expect(await closed, isNull);
      expect(find.byType(CatalogProductScreen), findsNothing);
    });

    testWidgets('with something written, it asks first', (tester) async {
      final closed = await open(tester);
      await tester.enterText(barcode, '613');
      await tester.pump();
      await goBack(tester);
      expect(find.text(en.unsavedChanges), findsOneWidget);

      await tester.tap(find.text(en.discard));
      await tester.pumpAndSettle();
      expect(await closed, isNull);
      expect(find.byType(CatalogProductScreen), findsNothing);
    });

    testWidgets('with another category, it asks too', (tester) async {
      await open(tester, product: semolina);
      await chooseCategory(tester, 'Pasta, rice & pulses');
      await goBack(tester);

      expect(find.text(en.unsavedChanges), findsOneWidget);
    });

    testWidgets('and can save from there', (tester) async {
      await open(tester, product: semolina);
      await tester.enterText(name, 'Semoule extra');
      await tester.pump();
      await goBack(tester);
      await tester.tap(find.text(en.save).last);
      await tester.pumpAndSettle();

      expect(sent().name, 'Semoule extra');
      expect(find.byType(CatalogProductScreen), findsOneWidget);
    });
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, product: cola, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await open(tester, product: cola, locale: locale);
      await tester.enterText(size, '2 L');
      await tester.enterText(name, '');
      await tapText(tester, l10n.productRemoved);
      await tester.enterText(barcode, '');
      await tapText(tester, l10n.save);

      expect(find.text(l10n.productNameRequired), findsOneWidget);
      expect(find.text(l10n.barcodeHint), findsNothing);
      expect(find.text(l10n.valueBefore('6134318001610')), findsOneWidget);
      expect(find.text(l10n.removalRequired), findsOneWidget);
      expectWholeWords(tester);
      await chooseCategory(tester, categories.last.nameIn(locale.languageCode));
      await tester.ensureVisible(find.text(l10n.remove));
      await tester.pumpAndSettle();
      await tapText(tester, l10n.remove);
      await tapText(tester, l10n.selectImage);
      expect(find.text(l10n.chooseFromGallery), findsOneWidget);
    });
  }
}
