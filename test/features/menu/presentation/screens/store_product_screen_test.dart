import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:delivery_manager/features/menu/presentation/screens/store_product_screen.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_form.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The form of a store's product in the manager's hands (the owner's ask,
/// 2026-12-30), as the store's own app has it: a photo, a barcode scanned or
/// typed, a name, a category among those of a kind of shops, how it is sold
/// and a price. The catalog finds a new one by its barcode and by its name,
/// and fills in all but the price. A new one can be followed by another.
void main() {
  late MockProductFormBloc form;
  late MockStoreCategoriesBloc shelves;
  late StreamController<ProductFormState> states;
  late StreamController<StoreCategoriesState> shelfStates;
  final en = lookupAppLocalizations(const Locale('en'));

  const code = '6130012345676';
  const semolina = MenuItem(
    id: 51,
    categoryId: 31,
    name: 'Semoule',
    price: 60,
    portionGrams: 500,
    storeCategoryId: 1,
  );
  const fineSemolina = CatalogProduct(
    id: 4,
    name: 'Semoule fine',
    unit: SaleUnit.kg,
    storeCategoryId: 1,
  );
  const sugar = CatalogProduct(
    id: 9,
    name: 'Sucre blanc',
    unit: SaleUnit.kg,
    storeCategoryId: 2,
    barcode: code,
  );
  const yeast = CatalogProduct(
    id: 7,
    name: 'Levure',
    unit: SaleUnit.piece,
    weightGrams: 500,
    storeCategoryId: 2,
    barcode: code,
  );

  StoreCategory category(int id, String name, [List<int> kindIds = const []]) =>
      StoreCategory(
        id: id,
        nameAr: name,
        nameFr: name,
        nameEn: name,
        kindIds: kindIds,
      );
  Kind kind(int id, String name) => Kind(
    id: id,
    nameAr: name,
    nameFr: name,
    nameEn: name,
    isStore: true,
    imageUrl: '',
    isActive: true,
    placesCount: 1,
  );

  /// Two categories of every kind of shops.
  final plain = StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: [category(1, 'Farines'), category(2, 'Sucre')],
    kinds: [kind(3, 'Alimentation')],
  );

  /// Those of a grocery, of a butcher, of both, and of every kind.
  final byKind = StoreCategoriesState(
    status: StoreCategoriesStatus.loaded,
    categories: [
      category(1, 'Farines', [3]),
      category(5, 'Viandes', [7]),
      category(6, 'Épices', [3, 7]),
      category(8, 'Sacs'),
    ],
    kinds: [kind(3, 'Alimentation'), kind(7, 'Boucherie'), kind(2, 'Magasins')],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    form = MockProductFormBloc();
    shelves = MockStoreCategoriesBloc();
    states = StreamController<ProductFormState>.broadcast();
    shelfStates = StreamController<StoreCategoriesState>.broadcast();
    whenListen(form, states.stream, initialState: const ProductFormState());
  });

  tearDown(() {
    states.close();
    shelfStates.close();
  });

  /// Opens the form over a page, and returns what it will close with.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    MenuItem? product,
    StoreCategoriesState? categories,
    int? kindId = 2,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(shelves, shelfStates.stream, initialState: categories ?? plain);
    return pumpOpener<Object?>(
      tester,
      (context) => Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<ProductFormBloc>.value(value: form),
              BlocProvider<StoreCategoriesBloc>.value(value: shelves),
            ],
            child: StoreProductScreen(
              place: Place(
                id: 9,
                name: 'Superette Nour',
                isStore: true,
                kindId: kindId,
              ),
              product: product,
            ),
          ),
        ),
      ),
      locale: locale,
      themeMode: themeMode,
    );
  }

  Finder field(String name) => find.byKey(ValueKey('product.$name'));
  final name = field('name');
  final price = field('price');
  final barcode = field('barcode');
  final grams = field('grams');
  final weight = field('weight');

  String typedIn(WidgetTester tester, Finder field) => tester
      .widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .controller
      .text;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text));

  Future<void> choose(WidgetTester tester, String list, String choice) async {
    await tap(tester, field(list));
    await tester.tap(find.text(choice).last);
    await tester.pumpAndSettle();
  }

  /// What a new product needs.
  Future<void> fillIn(
    WidgetTester tester, {
    String called = 'Levure',
    String? category = 'Sucre',
    String costs = '25',
  }) async {
    await tester.enterText(name, called);
    if (category != null) await choose(tester, 'category', category);
    await tester.enterText(price, costs);
    await tester.pump();
  }

  /// The form's next step.
  Future<void> answer(WidgetTester tester, ProductFormState state) async {
    states.add(state);
    await tester.pumpAndSettle();
  }

  /// The camera reads [digits].
  Future<void> scan(WidgetTester tester, String digits) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('delivery/barcode'),
      (_) async => digits,
    );
    await tap(tester, find.byTooltip(en.scanBarcode));
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  /// The events the form sent, oldest first (each read once).
  List<ProductFormEvent> added() =>
      verify(() => form.add(captureAny())).captured.cast<ProductFormEvent>();

  /// The product the form sent last.
  MenuItemDraft sent() => (added().last as SaveProductEvent).draft;

  ProductPhotoField photo(WidgetTester tester) =>
      tester.widget(find.byType(ProductPhotoField));

  group('a new product', () {
    testWidgets('by the piece: a name, a category and a price are enough', (
      tester,
    ) async {
      await open(tester);
      expect(find.text(en.addProduct), findsOneWidget);
      expect(find.text(en.deleteProduct), findsNothing);
      expect(find.text('Price of one piece (DZD)'), findsOneWidget);

      await fillIn(tester, called: ' Levure ');
      await tapText(tester, en.save);

      expect(
        sent(),
        const MenuItemDraft(
          restaurantId: 9,
          name: 'Levure',
          price: 25,
          unit: SaleUnit.piece,
          weightGrams: MenuItemDraft.notWeighed,
          storeCategoryId: 2,
          barcode: '',
        ),
      );
    });

    testWidgets('what a piece weighs is asked for once a driver\'s load is '
        'limited; what is sold by weight says it already', (tester) async {
      publicSettings.values['weight_limit_enabled'] = true;
      await open(tester);
      await fillIn(tester);
      await tapText(tester, en.save);
      expect(find.text(en.itemWeightInvalid(100)), findsOneWidget);
      verifyNever(() => form.add(any(that: isA<SaveProductEvent>())));

      await tester.enterText(weight, '500');
      await tapText(tester, en.save);
      expect(sent().weightGrams, 500);

      // The owner's ask, 2027-01-01
      await tapText(tester, en.kilogramsAbbr);
      await tester.enterText(weight, '5');
      await tapText(tester, en.save);
      expect(sent().weightGrams, 5000);

      await tapText(tester, en.soldByWeight);
      expect(weight, findsNothing);
      await tapText(tester, en.save);
      expect(sent().weightGrams, isNull);
    });

    testWidgets('by weight: the weight, its price, and the kilogram\'s', (
      tester,
    ) async {
      await open(tester);
      expect(find.text(en.weightSold), findsNothing);
      await fillIn(tester, costs: '60');
      await tapText(tester, en.soldByWeight);
      expect(find.text('Price of 1 kg (DZD)'), findsOneWidget);
      expect(find.textContaining('per kg'), findsNothing);

      await tapText(tester, '500 g');
      expect(find.text('Price of 500 g (DZD)'), findsOneWidget);
      expect(find.text('120 DZD per kg'), findsOneWidget);
      await tapText(tester, en.save);
      final byWeight = sent();
      expect((byWeight.unit, byWeight.portionGrams), (SaleUnit.kg, 500));

      await tapText(tester, en.soldByPiece);
      await tapText(tester, en.save);
      final byPiece = sent();
      expect((byPiece.unit, byPiece.portionGrams), (SaleUnit.piece, null));
    });

    testWidgets('any other weight is written in grams or in kilograms, from '
        '1 g to 25 kg', (
      tester,
    ) async {
      await open(tester);
      await fillIn(tester, costs: '60');
      await tapText(tester, en.soldByWeight);
      expect(grams, findsNothing);

      await tapText(tester, en.otherWeight);
      expect(find.text('Price of … (DZD)'), findsOneWidget);
      for (final refused in ['', '0', '25001']) {
        await tester.enterText(grams, refused);
        await tapText(tester, en.save);
        expect(find.text(en.itemWeightInvalid(25)), findsOneWidget, reason: refused);
      }
      verifyNever(() => form.add(any(that: isA<SaveProductEvent>())));

      for (final (written, price, perKilogram) in [
        ('1', 'Price of 1 g (DZD)', '60000 DZD per kg'),
        ('1500', 'Price of 1.5 kg (DZD)', '40 DZD per kg'),
      ]) {
        await tester.enterText(grams, written);
        await tester.pump();
        expect(find.text(price), findsOneWidget);
        expect(find.text(perKilogram), findsOneWidget);
        await tapText(tester, en.save);
        expect(sent().portionGrams, int.parse(written));
      }

      await tapText(tester, en.kilogramsAbbr);
      await tester.enterText(grams, '2.5');
      await tester.pump();
      expect(find.text('Price of 2.5 kg (DZD)'), findsOneWidget);
      await tapText(tester, en.save);
      expect(sent().portionGrams, 2500);
    });

    testWidgets('without what it needs nothing is sent: each says so, the '
        'first one in sight', (tester) async {
      await open(tester);
      await tapText(tester, en.save);

      expect(find.text(en.productNameRequired).hitTestable(), findsOneWidget);
      expect(find.text(en.storeCategoryRequired), findsOneWidget);
      expect(find.text(en.wholePriceRequired), findsOneWidget);
      verifyNever(() => form.add(any()));
    });

    testWidgets('a photo taken goes with it', (tester) async {
      await open(tester);
      await tapText(tester, en.selectImage);
      await tester.tap(find.text(en.takePhoto));
      await settleFiles(tester);
      await fillIn(tester);
      await tapText(tester, en.save);

      final draft = sent();
      expect(draft.photo!.path, imageCropper.cropped.single);
      expect(draft.withoutPhoto, isFalse);
    });

    testWidgets('saved, the form says so and closes with it', (tester) async {
      final closed = await open(tester);
      await fillIn(tester);
      await tapText(tester, en.save);
      await answer(tester, const ProductFormState(saved: semolina));

      expect(await closed, (product: semolina));
      expect(find.text(en.productSaved), findsOneWidget);
    });
  });

  group('another after it', () {
    testWidgets('starts empty, with the kind and the category kept', (
      tester,
    ) async {
      final closed = await open(tester, categories: byKind);
      await tapText(tester, en.selectImage);
      await tester.tap(find.text(en.takePhoto));
      await settleFiles(tester);
      await choose(tester, 'kind', 'Boucherie');
      await choose(tester, 'category', 'Viandes');
      await scan(tester, code);
      await answer(
        tester,
        const ProductFormState(
          found: CatalogProduct(
            id: 12,
            name: 'Merguez',
            unit: SaleUnit.kg,
            barcode: code,
          ),
        ),
      );
      await tapText(tester, en.otherWeight);
      await tester.enterText(grams, '300');
      await tester.enterText(price, '450');
      await tapText(tester, en.saveAndAddAnother);
      expect(sent().name, 'Merguez');

      await answer(tester, const ProductFormState(saved: semolina));
      expect(find.text(en.productSaved), findsOneWidget);
      expect(find.byType(StoreProductScreen), findsOneWidget);
      for (final empty in [barcode, name, price]) {
        expect(typedIn(tester, empty), isEmpty);
      }
      expect(photo(tester).photo, isNull);
      expect(find.text(en.chosenFromCatalog), findsNothing);
      expect(find.text(en.productNameRequired), findsNothing);
      expect(find.text('Boucherie'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(
              find.descendant(of: name, matching: find.byType(EditableText)),
            )
            .focusNode
            .hasFocus,
        isTrue,
      );

      await fillIn(tester, called: 'Kefta', category: null, costs: '80');
      await tapText(tester, en.save);
      expect(
        sent(),
        const MenuItemDraft(
          restaurantId: 9,
          name: 'Kefta',
          price: 80,
          unit: SaleUnit.piece,
          weightGrams: MenuItemDraft.notWeighed,
          storeCategoryId: 5,
          barcode: '',
        ),
      );

      // By weight, it is a kilogram again
      await tapText(tester, en.soldByWeight);
      expect(find.text('Price of 1 kg (DZD)'), findsOneWidget);

      // Saved with the other button, it closes this time
      states.add(const ProductFormState(isSaving: true));
      await answer(tester, const ProductFormState(saved: semolina));
      expect(await closed, (product: semolina));
    });

    testWidgets('left before anything is typed, it closes at once', (
      tester,
    ) async {
      await open(tester);
      await fillIn(tester);
      await tapText(tester, en.saveAndAddAnother);
      await answer(tester, const ProductFormState(saved: semolina));

      await goBack(tester);
      expect(find.byType(StoreProductScreen), findsNothing);
    });
  });

  group('the kind of shops and the category', () {
    testWidgets('open on the store\'s own kind, with its categories and those '
        'of every kind, "Other products" last', (tester) async {
      await open(tester, categories: byKind, kindId: 7);
      expect(find.text('Boucherie'), findsOneWidget);
      await tap(tester, field('category'));

      double top(String text) => tester.getTopLeft(find.text(text).last).dy;
      final shown = ['Viandes', 'Épices', 'Sacs', en.otherProducts];
      expect(
        [for (final text in shown) top(text)],
        [for (final text in shown) top(text)]..sort(),
      );
      expect(find.text('Farines'), findsNothing);
    });

    testWidgets('of a kind no category names, open on all of them', (
      tester,
    ) async {
      await open(tester, categories: byKind, kindId: 2);
      expect(find.text(en.allKinds), findsOneWidget);
      await tap(tester, field('category'));

      for (final category in ['Farines', 'Viandes', 'Épices', 'Sacs']) {
        expect(find.text(category), findsOneWidget);
      }
    });

    testWidgets('another kind takes away a category it does not have', (
      tester,
    ) async {
      await open(tester, categories: byKind);
      await choose(tester, 'category', 'Épices');
      await choose(tester, 'kind', 'Boucherie');
      expect(find.text('Épices'), findsOneWidget, reason: 'both use it');

      await choose(tester, 'category', 'Viandes');
      await choose(tester, 'kind', 'Alimentation');
      expect(find.text('Viandes'), findsNothing);
      await tapText(tester, en.save);
      expect(find.text(en.storeCategoryRequired), findsOneWidget);
    });

    testWidgets('a product whose category is of another kind opens on all of '
        'them, and stays there', (tester) async {
      await open(tester, categories: byKind, kindId: 7, product: semolina);
      expect(find.text('Farines'), findsOneWidget);
      expect(find.text(en.allKinds), findsOneWidget);

      await choose(tester, 'category', 'Viandes');
      expect(find.text(en.allKinds), findsOneWidget);
    });

    testWidgets('no category names a kind: there is no kind to choose. "Other '
        'products" is a choice', (tester) async {
      await open(tester);
      expect(field('kind'), findsNothing);

      await fillIn(tester, category: en.otherProducts);
      await tapText(tester, en.save);
      expect(sent().storeCategoryId, MenuItemDraft.otherProducts);
    });

    testWidgets('a product with none opens on "Other products"', (
      tester,
    ) async {
      const candles = MenuItem(
        id: 52,
        categoryId: 32,
        name: 'Bougies',
        price: 90,
      );
      await open(tester, product: candles, categories: byKind, kindId: 7);
      expect(find.text(en.otherProducts), findsOneWidget);
      expect(find.text('Boucherie'), findsOneWidget);

      await tapText(tester, en.save);
      expect(sent().storeCategoryId, MenuItemDraft.otherProducts);
    });

    testWidgets('not read yet, nothing can be chosen; not read at all, Retry '
        'asks again and a product keeps its own', (tester) async {
      await open(
        tester,
        product: semolina,
        categories: const StoreCategoriesState(),
      );
      expect(field('kind'), findsOneWidget);
      await tap(tester, field('category'));
      expect(find.text(en.otherProducts), findsNothing);

      shelfStates.add(
        const StoreCategoriesState(status: StoreCategoriesStatus.error),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.categoriesNotRead), findsOneWidget);
      await tapText(tester, en.retry);
      verify(() => shelves.add(const LoadStoreCategoriesEvent())).called(1);
      await tester.enterText(price, '75');
      await tapText(tester, en.save);
      expect(sent().storeCategoryId, 1);

      shelfStates.add(plain);
      await tester.pumpAndSettle();
      expect(find.text(en.categoriesNotRead), findsNothing);
      expect(find.text('Farines'), findsOneWidget);
    });
  });

  group('the catalog', () {
    Future<void> suggest(
      WidgetTester tester, [
      List<CatalogProduct> products = const [fineSemolina, sugar],
    ]) async {
      await tester.enterText(name, 's');
      await answer(tester, ProductFormState(suggestions: products));
    }

    testWidgets('is asked once the typing stops', (tester) async {
      await open(tester);
      await tester.enterText(name, 'se');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(name, 'sem ');
      await tester.pump(const Duration(milliseconds: 499));
      verifyNever(() => form.add(any()));

      await tester.pump(const Duration(milliseconds: 1));
      expect(added(), [const SearchCatalogEvent('sem')]);
    });

    testWidgets('is not asked once the product is saved: its answer would let '
        'it be saved twice', (tester) async {
      await open(tester);
      await fillIn(tester);
      await tester.enterText(name, 'Levure chimique');
      tester.widget<MenuForm>(find.byType(MenuForm)).onSave();
      await tester.pump(const Duration(seconds: 1));

      expect(sent().name, 'Levure chimique');
    });

    testWidgets('what it suggests shows above the keyboard', (tester) async {
      const keyboard = 300.0;
      await open(tester);
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboard * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.tap(name);
      await tester.pumpAndSettle();
      await suggest(tester, [
        for (final id in [1, 2, 3])
          CatalogProduct(id: id, name: 'Levure $id', unit: SaleUnit.piece),
      ]);

      expect(
        tester.getRect(find.text('Levure 3')).bottom,
        lessThan(phoneSize.height - keyboard),
      );
      expect(tester.getRect(name).top, greaterThan(0), reason: 'still seen');
    });

    testWidgets('one tap fills in the name, the category and the unit: only '
        'the price is written', (tester) async {
      await open(tester);
      await suggest(tester);
      expect(find.text(en.fromTheCatalog), findsOneWidget);

      await tapText(tester, 'Semoule fine');
      expect(typedIn(tester, name), 'Semoule fine');
      expect(find.text(en.chosenFromCatalog), findsOneWidget);
      // The name chosen is not searched again
      expect(added().last, const SearchCatalogEvent(''));
      await answer(tester, const ProductFormState());
      await tester.pump(const Duration(seconds: 1));
      verifyNever(() => form.add(any()));

      await tester.enterText(price, '110');
      await tapText(tester, en.save);
      expect(
        sent(),
        const MenuItemDraft(
          restaurantId: 9,
          name: 'Semoule fine',
          price: 110,
          unit: SaleUnit.kg,
          portionGrams: 1000,
          storeCategoryId: 1,
          barcode: '',
          catalogProductId: 4,
        ),
      );
    });

    testWidgets('one of its products without a category leaves the one chosen', (
      tester,
    ) async {
      await open(tester);
      await choose(tester, 'category', 'Sucre');
      await suggest(tester, const [
        CatalogProduct(id: 9, name: 'Levure', unit: SaleUnit.piece),
      ]);
      await tapText(tester, 'Levure');
      await tester.enterText(price, '25');
      await tapText(tester, en.save);

      expect(sent().storeCategoryId, 2);
    });

    testWidgets('one by the piece comes with its weight, which goes with it; '
        'one typed here stays', (tester) async {
      await open(tester);
      await suggest(tester, const [yeast]);
      await tapText(tester, 'Levure');
      expect(typedIn(tester, weight), '500');

      await tap(tester, find.byTooltip(en.clearName));
      expect(typedIn(tester, weight), isEmpty);

      await tester.enterText(weight, '480');
      await suggest(tester, const [
        CatalogProduct(id: 9, name: 'Bougies', unit: SaleUnit.piece),
      ]);
      await tapText(tester, 'Bougies');
      expect(typedIn(tester, weight), '480', reason: 'the catalog has none');
      await tap(tester, find.byTooltip(en.clearName));
      expect(typedIn(tester, weight), '480');
    });

    testWidgets('its name can be completed; emptied, the product is no longer '
        'the catalog\'s', (tester) async {
      await open(tester);
      await suggest(tester);
      await tapText(tester, 'Semoule fine');

      await tester.enterText(name, 'Semoule fine, sac de 5 kg');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(en.chosenFromCatalog), findsOneWidget);

      await tap(tester, find.byTooltip(en.clearName));
      expect(find.text(en.chosenFromCatalog), findsNothing);

      await tester.enterText(name, 'Sucre');
      await tester.enterText(price, '95');
      await tapText(tester, en.save);
      expect(sent().catalogProductId, isNull);
    });

    testWidgets('its photo is shown, even after one\'s own was removed, and '
        'can be refused', (tester) async {
      const url = 'http://test.local/storage/catalog/semoule.jpg';
      await open(tester);
      photo(tester).onChanged(null);
      await tester.pumpAndSettle();
      await suggest(tester, const [
        CatalogProduct(
          id: 4,
          name: 'Semoule fine',
          unit: SaleUnit.kg,
          storeCategoryId: 1,
          imageUrl: url,
        ),
      ]);
      await tapText(tester, 'Semoule fine');
      expect(photo(tester).url, url);
      await tester.enterText(price, '110');
      await tapText(tester, en.save);
      expect(sent().withoutPhoto, isFalse);

      await tapText(tester, en.remove);
      expect(photo(tester).url, isNull);
      await tapText(tester, en.save);
      expect(sent().withoutPhoto, isTrue);
    });
  });

  testWidgets('a product of the catalog comes as shops read it: its name, its '
      'brand and its size, without a photo of Open Food Facts', (tester) async {
    const cola = CatalogProduct(
      id: 8,
      name: 'Cola',
      brand: 'Amazone',
      size: '1 L',
      unit: SaleUnit.piece,
      barcode: '6134318001610',
      storeCategoryId: 1,
      imageUrl: 'http://test.local/storage/catalog/off/6134318001610.jpg',
    );
    await open(tester);
    await tester.enterText(name, 'col');
    await answer(tester, const ProductFormState(suggestions: [cola]));
    await tapText(tester, 'Cola Amazone 1 L');
    expect(typedIn(tester, name), 'Cola Amazone 1 L');
    expect(photo(tester).url, isNull);

    // Another barcode is another product's: its name goes whole
    await scan(tester, '96385074');
    await answer(tester, const ProductFormState(isUnknownBarcode: true));
    expect(typedIn(tester, name), isEmpty);
  });

  group('the barcode', () {
    testWidgets('scanned, of a product of the catalog: it fills itself in', (
      tester,
    ) async {
      await open(tester);
      await scan(tester, code);
      expect(added(), [const FindBarcodeEvent(code)]);

      await answer(tester, const ProductFormState(found: sugar));
      expect(find.text(en.chosenFromCatalog), findsOneWidget);
      expect(added(), [const SearchCatalogEvent('')]);

      await tester.enterText(price, '95');
      await tapText(tester, en.save);
      expect(
        sent(),
        const MenuItemDraft(
          restaurantId: 9,
          name: 'Sucre blanc',
          price: 95,
          unit: SaleUnit.kg,
          portionGrams: 1000,
          storeCategoryId: 2,
          barcode: code,
          catalogProductId: 9,
        ),
      );
    });

    testWidgets('typed, is looked for once whole; not in the catalog, it says '
        'so and is kept', (tester) async {
      await open(tester);
      expect(find.text(en.barcodeHint), findsOneWidget);
      await tester.enterText(barcode, '9638507');
      await tester.pump(const Duration(milliseconds: 500));
      expect(added(), [const SearchCatalogEvent('')]);
      await tester.enterText(barcode, '96385074');
      await tester.pump(const Duration(milliseconds: 499));
      verifyNever(() => form.add(any()));
      await tester.pump(const Duration(milliseconds: 1));
      expect(added(), [const FindBarcodeEvent('96385074')]);

      await answer(tester, const ProductFormState(isUnknownBarcode: true));
      expect(find.text(en.barcodeUnknown), findsOneWidget);

      await fillIn(tester);
      await tapText(tester, en.save);
      final draft = sent();
      expect((draft.barcode, draft.catalogProductId), ('96385074', null));
    });

    testWidgets('of another product, scanned after one was found: nothing of '
        'the first stays', (tester) async {
      await open(tester);
      await scan(tester, code);
      await answer(tester, const ProductFormState(found: yeast));
      expect(typedIn(tester, weight), '500');

      await scan(tester, '96385074');
      await answer(tester, const ProductFormState(isUnknownBarcode: true));

      expect(typedIn(tester, name), isEmpty);
      expect(typedIn(tester, weight), isEmpty);
      expect(find.text(en.chosenFromCatalog), findsNothing);
      expect(find.text(en.barcodeUnknown), findsOneWidget);
    });

    testWidgets('comes with a product chosen by its name, unless one was '
        'scanned; the name emptied, it goes', (tester) async {
      Future<void> chooseSugar() async {
        await tester.enterText(name, 'suc');
        await answer(
          tester,
          const ProductFormState(suggestions: [sugar]),
        );
        await tapText(tester, 'Sucre blanc');
      }

      await open(tester);
      await chooseSugar();
      expect(typedIn(tester, barcode), code);

      await tap(tester, find.byTooltip(en.clearName));
      expect(typedIn(tester, barcode), isEmpty);

      await scan(tester, '96385074');
      await chooseSugar();
      expect(typedIn(tester, barcode), '96385074');
    });
  });

  group('a product of the store', () {
    testWidgets('opens filled in, is looked for nowhere, and is saved under '
        'its own id', (tester) async {
      final closed = await open(
        tester,
        product: const MenuItem(
          id: 51,
          categoryId: 31,
          name: 'Semoule',
          price: 60,
          portionGrams: 300,
          storeCategoryId: 1,
          barcode: code,
        ),
      );
      expect(find.text(en.editProduct), findsOneWidget);
      expect(find.text(en.saveAndAddAnother), findsNothing);
      expect(
        [for (final field in [barcode, name, price, grams]) typedIn(tester, field)],
        [code, 'Semoule', '60', '300'],
      );
      expect(find.text('Price of 300 g (DZD)'), findsOneWidget);

      await tester.enterText(name, 'Semoule extra');
      await tester.pump(const Duration(seconds: 1));
      await scan(tester, '96385074');
      await tester.pump(const Duration(seconds: 1));
      verifyNever(() => form.add(any()));
      await tapText(tester, '250 g');
      expect(grams, findsNothing);
      await tapText(tester, en.save);
      expect(
        sent(),
        const MenuItemDraft(
          restaurantId: 9,
          id: 51,
          name: 'Semoule extra',
          price: 60,
          unit: SaleUnit.kg,
          portionGrams: 250,
          storeCategoryId: 1,
          barcode: '96385074',
        ),
      );

      await answer(tester, const ProductFormState(saved: semolina));
      expect(await closed, (product: semolina));
    });

    testWidgets('loses its photo and its barcode, and keeps its weight', (
      tester,
    ) async {
      await open(
        tester,
        product: const MenuItem(
          id: 51,
          categoryId: 31,
          name: 'Semoule',
          price: 60,
          weightGrams: 500,
          photoUrl: 'http://test.local/storage/menu_items/semoule.jpg',
          barcode: code,
        ),
      );
      await tapText(tester, en.remove);
      await tester.enterText(barcode, '');
      await tapText(tester, en.save);

      final draft = sent();
      expect((draft.withoutPhoto, draft.barcode), (true, ''));
      expect(draft.weightGrams, 500);
    });

    testWidgets('is deleted only once confirmed: it closes with none', (
      tester,
    ) async {
      final closed = await open(tester, product: semolina);

      await tapText(tester, en.deleteProduct);
      expect(find.text(en.deleteItemQuestion('Semoule')), findsOneWidget);
      await tester.tap(find.text(en.delete));
      await tester.pumpAndSettle();
      expect(added(), [
        const DeleteProductEvent((restaurantId: 9, id: 51)),
      ]);

      await answer(tester, const ProductFormState(isDeleted: true));
      expect(await closed, (product: null));
      expect(find.text(en.productDeleted), findsOneWidget);
    });
  });

  testWidgets('while it is sent, nothing can be tapped; refused, it stays with '
      'what was typed and says why', (tester) async {
    await open(tester);
    await fillIn(tester);
    await tester.ensureVisible(find.text(en.save));
    await tester.pumpAndSettle();
    states.add(const ProductFormState(isSaving: true));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await answer(tester, const ProductFormState(actionFailure: 'Nom refusé'));
    expect(find.text('Nom refusé'), findsOneWidget);
    expect(typedIn(tester, name), 'Levure');
  });

  group('leaving', () {
    testWidgets('untouched, it closes at once, with nothing', (tester) async {
      final closed = await open(tester, product: semolina);
      await goBack(tester);

      expect(await closed, isNull);
      expect(find.byType(StoreProductScreen), findsNothing);
    });

    for (final (what, change) in <(String, Future<void> Function(WidgetTester))>[
      ('a price typed', (tester) => tester.enterText(price, '75')),
      ('a barcode half typed', (tester) => tester.enterText(barcode, '96')),
      ('another category', (tester) => choose(tester, 'category', 'Sucre')),
      ('another weight', (tester) => tapText(tester, '250 g')),
      ('another way to sell it', (tester) => tapText(tester, en.soldByPiece)),
    ]) {
      testWidgets('with $what, it asks first', (tester) async {
        final closed = await open(tester, product: semolina);
        await change(tester);
        await tester.pumpAndSettle();
        await goBack(tester);
        expect(find.text(en.unsavedChanges), findsOneWidget);

        await tester.tap(find.text(en.discard));
        await tester.pumpAndSettle();
        expect(await closed, isNull);
        verifyNever(() => form.add(any()));
      });
    }
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, product: semolina, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}, the longest texts '
        'too', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      const longest = 'المعكرونة والأرز والبقوليات المجففة';
      await open(
        tester,
        locale: locale,
        kindId: 3,
        categories: StoreCategoriesState(
          status: StoreCategoriesStatus.loaded,
          categories: [
            category(1, longest, [3]),
          ],
          kinds: [kind(3, 'Boulangerie, pâtisserie et viennoiserie')],
        ),
      );
      await answer(
        tester,
        const ProductFormState(
          suggestions: [
            CatalogProduct(
              id: 4,
              name: 'Semoule de blé dur extra fine pour pâtisserie, sac de 5 kg',
              unit: SaleUnit.kg,
            ),
          ],
        ),
      );
      expect(find.text(l10n.fromTheCatalog), findsOneWidget);
      await answer(tester, const ProductFormState(isUnknownBarcode: true));
      expect(find.text(l10n.barcodeUnknown), findsOneWidget);

      await tapText(tester, l10n.soldByWeight);
      await tapText(tester, l10n.gramsAmount(100));
      await tester.enterText(price, '99999');
      await tester.pump();
      expect(
        find.text(l10n.pricePerKg(999990, l10n.currency)),
        findsOneWidget,
      );
      expect(find.text(l10n.weightSoldHint), findsOneWidget);

      await tapText(tester, l10n.otherWeight);
      await tester.enterText(grams, '0');
      await tester.enterText(price, '');
      await tapText(tester, l10n.save);
      for (final refusal in [
        l10n.productNameRequired,
        l10n.storeCategoryRequired,
        l10n.itemWeightInvalid(25),
        l10n.wholePriceRequired,
      ]) {
        expect(find.text(refusal), findsOneWidget, reason: refusal);
      }
      await choose(tester, 'category', longest);

      shelfStates.add(
        const StoreCategoriesState(status: StoreCategoriesStatus.error),
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.categoriesNotRead), findsOneWidget);
    });
  }
}
