import 'dart:io';

import 'package:clock/clock.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/menu/data/datasource/menu_remote_data_source.dart';
import 'package:delivery_manager/features/menu/data/models/menu_models.dart';
import 'package:delivery_manager/features/menu/data/repository/menu_repository_impl.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/domain/repository/base_menu_repository.dart';
import 'package:delivery_manager/features/menu/domain/usecases/menu_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/platform.dart';
import '../../../helpers/usecases.dart';
import '../menu_json.dart';

class _MockSource extends Mock implements BaseMenuRemoteDataSource {}

class _MockRepository extends Mock implements BaseMenuRepository {}

/// A restaurant's menu and a store's products in the manager's hands (the
/// owner's ask, 2026-12-30): what their own apps write, by the server's
/// `/manager/restaurants/{id}/…`.
void main() {
  const categories = '/manager/restaurants/4/categories';
  const items = '/manager/restaurants/4/menu-items';
  const options = '/manager/restaurants/4/options';

  // A minute after the count of [lastPlace] starts
  final aMinuteIn = Clock.fixed(DateTime(2026, 1, 1, 0, 1));

  group('what the server sends', () {
    test('a category: its dishes, and whether customers see it', () {
      final pizzas = MenuCategoryModel.fromJson(
        menuCategoryJson(active: false),
      );

      expect(pizzas.name, 'Pizzas');
      expect(pizzas.isShown, isFalse);
      expect((pizzas.dishes, pizzas.availableDishes), (12, 10));
      expect(pizzas.photoUrl, isNull);
    });

    test('a category\'s photo gets the server\'s address, an outside one '
        'keeps its own', () {
      dotenv.loadFromString(envString: 'HOST_URL=https://api.example.dz');

      String? photoOf(String url) =>
          MenuCategoryModel.fromJson(menuCategoryJson(photo: url)).photoUrl;

      expect(
        photoOf('/storage/categories/4/pizzas.jpg'),
        'https://api.example.dz/storage/categories/4/pizzas.jpg',
      );
      expect(photoOf('https://cdn.dz/a.jpg'), 'https://cdn.dz/a.jpg');
    });

    test('a dish: its words, and its options by their id', () {
      final dish = MenuItemModel.fromJson(
        dishJson(
          photo: 'https://api.example.dz/storage/menu-items/3/m.jpg',
          weight: 380,
          options: {1: 'no', 2: 'extra', 5: 'normal'},
        ),
      );

      expect(dish.categoryId, 3);
      expect((dish.price, dish.preparationMinutes), (450, 15));
      expect(dish.weightGrams, 380);
      expect(dish.withAvailable(false).weightGrams, 380);
      expect(dish.photoUrl, endsWith('/3/m.jpg'));
      expect(dish.ingredients, ['Tomate', 'Mozzarella']);
      expect(dish.searchKeywords, ['pizza']);
      expect(dish.options, {
        1: OptionState.no,
        2: OptionState.extra,
        5: OptionState.normal,
      });
    });

    test('the ingredients its restaurant is out of; none from a server that '
        'does not say', () {
      final dish = MenuItemModel.fromJson(dishJson(missing: ['Tomate']));

      expect(dish.missingIngredients, ['Tomate']);
      expect(dish.withAvailable(false).missingIngredients, ['Tomate']);
      expect(
        MenuItemModel.fromJson(
          dishJson()..remove('missing_ingredients'),
        ).missingIngredients,
        isEmpty,
      );
    });

    test('a dish without words has empty lists, and one just saved comes '
        'without its options', () {
      final json = dishJson(ingredients: null, searchKeywords: null)
        ..remove('options');

      final dish = MenuItemModel.fromJson(json);

      expect(dish.ingredients, isEmpty);
      expect(dish.searchKeywords, isEmpty);
      expect(dish.options, isEmpty);
    });

    test('a store\'s product: the weight sold, its category and its '
        'barcode', () {
      final semolina = MenuItemModel.fromJson(productJson());

      expect((semolina.price, semolina.portionGrams), (60, 500));
      expect(semolina.storeCategoryId, 7);
      expect(semolina.barcode, '6130001000017');
    });

    test('a product sold by the piece, of no category', () {
      final yeast = MenuItemModel.fromJson(
        productJson(grams: null, storeCategoryId: null, barcode: null),
      );

      expect(yeast.portionGrams, isNull);
      expect(yeast.weightGrams, isNull, reason: 'not weighed yet');
      expect(yeast.storeCategoryId, isNull);
      expect(yeast.barcode, isNull);
    });

    test('an option, and how many dishes have it', () {
      final olives = MenuOptionModel.fromJson(menuOptionJson());

      expect((olives.id, olives.name, olives.dishes), (1, 'Olives', 2));
      expect(olives.isAvailable, isTrue);
    });

    test('an option switched off; one of an older server is on', () {
      expect(
        MenuOptionModel.fromJson(menuOptionJson(isAvailable: false)).isAvailable,
        isFalse,
      );
      expect(
        MenuOptionModel.fromJson(
          menuOptionJson()..remove('is_available'),
        ).isAvailable,
        isTrue,
      );
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late MenuRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = MenuRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('gives every category, page after page: they are ordered whole', () async {
      backend.replyInTurn('GET', categories, [
        FakeReply(200, menuPageJson([menuCategoryJson()], lastPage: 2)),
        FakeReply(
          200,
          menuPageJson([menuCategoryJson(id: 8)], page: 2, lastPage: 2),
        ),
      ]);

      final all = await source.getCategories(4);

      expect(all.map((category) => category.id), [3, 8]);
      expect(backend.requests.map((request) => request.query), [
        {'page': 1, 'per_page': 100},
        {'page': 2, 'per_page': 100},
      ]);
    });

    test('adds a category, last in the list', () async {
      backend.reply(
        'POST',
        categories,
        status: 201,
        body: ok(menuCategoryJson(id: 9, name: 'Boissons')),
      );

      final added = await withClock(
        aMinuteIn,
        () => source.saveCategory(
          const CategoryDraft(restaurantId: 4, name: 'Boissons', isShown: true),
        ),
      );

      expect(added.id, 9);
      expect(backend.last('POST', categories).json, {
        'name': 'Boissons',
        'is_active': true,
        'sort_order': 60,
      });
    });

    test('changes only what a category\'s draft says', () async {
      backend.reply('PUT', '$categories/3', body: ok(menuCategoryJson()));

      await source.saveCategory(
        const CategoryDraft(restaurantId: 4, id: 3, isShown: false),
      );
      expect(backend.last('PUT', '$categories/3').json, {'is_active': false});

      await source.saveCategory(
        const CategoryDraft(restaurantId: 4, id: 3, withoutPhoto: true),
      );
      expect(backend.last('PUT', '$categories/3').json, {'image': ''});
    });

    test('takes a category\'s photo in a form, its switch as a 1', () async {
      final photo = File('${testTempFolder.path}/pizzas.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      backend.reply('POST', '$categories/3', body: ok(menuCategoryJson()));

      await source.saveCategory(
        CategoryDraft(
          restaurantId: 4,
          id: 3,
          name: 'Pizzas',
          isShown: true,
          photo: photo,
        ),
      );

      final form = backend.last('POST', '$categories/3').data as FormData;
      expect(
        {for (final field in form.fields) field.key: field.value},
        {'_method': 'PUT', 'name': 'Pizzas', 'is_active': '1'},
      );
      expect(form.files.single.key, 'image');
      expect(form.files.single.value.filename, 'pizzas.jpg');
    });

    test('deletes a category, and orders them all', () async {
      backend.reply('DELETE', '$categories/3', body: ok(null));
      backend.reply('PUT', '$categories/order', body: ok(null));

      await source.deleteCategory((restaurantId: 4, id: 3));
      await source.orderCategories(
        const MenuOrder(restaurantId: 4, ids: [8, 3]),
      );

      expect(backend.count('DELETE', '$categories/3'), 1);
      expect(backend.last('PUT', '$categories/order').json, {
        'ids': [8, 3],
      });
    });

    test('gives a category\'s dishes', () async {
      backend.reply('GET', items, body: menuPageJson([dishJson()]));

      final dishes = await source.getDishes((restaurantId: 4, id: 3));

      expect(dishes.single.name, 'Margherita');
      expect(backend.last('GET', items).query, {
        'category_id': 3,
        'page': 1,
        'per_page': 100,
      });
    });

    test('adds a dish, last in its category', () async {
      backend.reply('POST', items, status: 201, body: ok(dishJson(id: 30)));

      final added = await withClock(
        aMinuteIn,
        () => source.saveItem(
          const MenuItemDraft(
            restaurantId: 4,
            categoryId: 3,
            name: 'Margherita',
            price: 450,
            preparationMinutes: 15,
            weightGrams: 380,
            isAvailable: true,
            ingredients: ['Tomate'],
            searchKeywords: [],
          ),
        ),
      );

      expect(added.id, 30);
      expect(backend.last('POST', items).json, {
        'category_id': 3,
        'sort_order': 60,
        'name': 'Margherita',
        'price': 450,
        'preparation_time_minutes': 15,
        'weight_grams': 380,
        'is_available': true,
        'ingredients': ['Tomate'],
        'search_keywords': <String>[],
      });
    });

    test('changes only what a dish\'s draft says: its switch alone', () async {
      backend.reply('PUT', '$items/21', body: ok(dishJson()));

      await source.saveItem(
        const MenuItemDraft(restaurantId: 4, id: 21, isAvailable: false),
      );

      expect(backend.last('PUT', '$items/21').json, {'is_available': false});
    });

    test('takes a dish\'s photo in a form, its lists written flat, and one '
        'emptied as an empty field', () async {
      final photo = File('${testTempFolder.path}/dish.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      final sentAgain = <Object?>[];
      source = MenuRemoteDataSource(
        dio: testDio(
          backend,
          interceptors: [
            InterceptorsWrapper(
              onRequest: (request, handler) {
                sentAgain.add(request.extra['originalData']);
                handler.next(request);
              },
            ),
          ],
        ),
        logger: silentLogger(),
      );
      backend.reply('POST', '$items/21', body: ok(dishJson()));

      await source.saveItem(
        MenuItemDraft(
          restaurantId: 4,
          id: 21,
          name: 'Margherita',
          weightGrams: MenuItemDraft.notWeighed,
          isAvailable: false,
          ingredients: const ['Tomate', 'Basilic'],
          searchKeywords: const [],
          photo: photo,
        ),
      );

      final fields = {
        '_method': 'PUT',
        'name': 'Margherita',
        'is_available': 0,
        'ingredients[0]': 'Tomate',
        'ingredients[1]': 'Basilic',
        'search_keywords': '',
        'weight_grams': '',
      };
      final form = backend.last('POST', '$items/21').data as FormData;
      expect(
        {for (final field in form.fields) field.key: field.value},
        fields.map((key, value) => MapEntry(key, '$value')),
      );
      // What the form is built again from after a failed connection: an empty
      // list would be left out of it
      expect(sentAgain.single, {...fields, 'image': photo});
    });

    test('ticks a dish\'s options, all of them at once', () async {
      backend.reply('PUT', '$items/21/options', body: ok({'options': []}));

      await source.tickOptions(
        const DishTicks(
          restaurantId: 4,
          dishId: 21,
          ticks: {1: OptionState.no, 5: OptionState.extra},
        ),
      );

      expect(backend.last('PUT', '$items/21/options').json, {
        'options': [
          {'option_id': 1, 'default_state': 'no'},
          {'option_id': 5, 'default_state': 'extra'},
        ],
      });
    });

    test('deletes a dish, and orders those of a category', () async {
      backend.reply('DELETE', '$items/21', body: ok(null));
      backend.reply('PUT', '$items/order', body: ok(null));

      await source.deleteItem((restaurantId: 4, id: 21));
      await source.orderDishes(
        const MenuOrder(restaurantId: 4, categoryId: 3, ids: [22, 20]),
      );

      expect(backend.count('DELETE', '$items/21'), 1);
      expect(backend.last('PUT', '$items/order').json, {
        'category_id': 3,
        'ids': [22, 20],
      });
    });

    test('gives a store\'s products 10 at a time, the newest first', () async {
      backend.reply(
        'GET',
        items,
        body: menuPageJson([productJson()], lastPage: 2),
      );

      final page = await source.getProducts(
        const ProductsQuery(restaurantId: 4),
      );

      expect(page.products.single.name, 'Semoule');
      expect(page.hasMore, isTrue);
      expect(backend.last('GET', items).query, {
        'sort_by': 'id',
        'sort_order': 'desc',
        'page': 1,
        'per_page': 10,
      });
    });

    test('finds a store\'s products by their name, up to the last page', () async {
      backend.reply(
        'GET',
        items,
        body: menuPageJson([productJson()], page: 2, lastPage: 2),
      );

      final page = await source.getProducts(
        const ProductsQuery(restaurantId: 4, search: 'sem').nextPage(),
      );

      expect(page.hasMore, isFalse);
      final asked = backend.last('GET', items).query;
      expect((asked['search'], asked['page']), ('sem', 2));
    });

    test('adds a product sold by weight, from the catalog\'s one', () async {
      backend.reply('POST', items, status: 201, body: ok(productJson()));

      await source.saveItem(
        const MenuItemDraft(
          restaurantId: 4,
          name: 'Semoule',
          price: 60,
          unit: SaleUnit.kg,
          portionGrams: 500,
          storeCategoryId: 7,
          barcode: '6130001000017',
          catalogProductId: 12,
        ),
      );

      expect(backend.last('POST', items).json, {
        'name': 'Semoule',
        'price': 60,
        'unit': 'kg',
        'portion_grams': 500,
        'store_category_id': 7,
        'barcode': '6130001000017',
        'catalog_product_id': 12,
      });
    });

    test('puts a product among the others, by the piece, without a '
        'barcode', () async {
      backend.reply('PUT', '$items/51', body: ok(productJson()));

      await source.saveItem(
        const MenuItemDraft(
          restaurantId: 4,
          id: 51,
          unit: SaleUnit.piece,
          weightGrams: MenuItemDraft.notWeighed,
          storeCategoryId: MenuItemDraft.otherProducts,
          barcode: '',
        ),
      );

      expect(backend.last('PUT', '$items/51').json, {
        'unit': 'piece',
        'weight_grams': null,
        'store_category_id': null,
        'barcode': '',
      });
    });

    test('says a product is of no category in a form too', () async {
      final photo = File('${testTempFolder.path}/product.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      final sentAgain = <Object?>[];
      source = MenuRemoteDataSource(
        dio: testDio(
          backend,
          interceptors: [
            InterceptorsWrapper(
              onRequest: (request, handler) {
                sentAgain.add(request.extra['originalData']);
                handler.next(request);
              },
            ),
          ],
        ),
        logger: silentLogger(),
      );
      backend.reply('POST', items, status: 201, body: ok(productJson()));

      await source.saveItem(
        MenuItemDraft(
          restaurantId: 4,
          name: 'Semoule',
          storeCategoryId: MenuItemDraft.otherProducts,
          photo: photo,
        ),
      );

      const fields = {'name': 'Semoule', 'store_category_id': ''};
      final form = backend.last('POST', items).data as FormData;
      expect({
        for (final field in form.fields) field.key: field.value,
      }, fields);
      // A null would be left out of the form built again from this
      expect(sentAgain.single, {...fields, 'image': photo});
    });

    test('answers every change of the options with the whole list', () async {
      final list = menuOptionsJson([
        menuOptionJson(),
        menuOptionJson(id: 2, name: 'Fromage'),
      ]);
      backend.reply('GET', options, body: list);
      backend.reply('POST', options, status: 201, body: list);
      backend.reply('PUT', '$options/2', body: list);
      backend.reply('DELETE', '$options/3', body: list);
      backend.reply('PUT', '$options/order', body: list);

      for (final change in [
        () => source.getOptions(4),
        () => source.saveOption((
          restaurantId: 4,
          id: null,
          name: 'Fromage',
          isAvailable: null,
        )),
        () => source.saveOption((
          restaurantId: 4,
          id: 2,
          name: 'Fromage',
          isAvailable: null,
        )),
        () => source.deleteOption((restaurantId: 4, id: 3)),
        () => source.orderOptions(const MenuOrder(restaurantId: 4, ids: [1, 2])),
      ]) {
        expect((await change()).map((option) => option.name), [
          'Olives',
          'Fromage',
        ]);
      }

      expect(backend.last('POST', options).json, {'name': 'Fromage'});
      expect(backend.last('PUT', '$options/2').json, {'name': 'Fromage'});
      expect(backend.last('PUT', '$options/order').json, {
        'ids': [1, 2],
      });
    });

    // The owner's ask, 2027-01-01
    test('reads and changes the ingredients at their own address', () async {
      const path = '/manager/restaurants/4/ingredients';
      final source = MenuRemoteDataSource(
        dio: testDio(backend),
        word: 'ingredient',
      );
      final list = menuOptionsJson([
        menuOptionJson(name: 'Tomate'),
      ], word: 'ingredient');
      backend.reply('GET', path, body: list);
      backend.reply('POST', path, status: 201, body: list);
      backend.reply('PUT', '$path/2', body: list);
      backend.reply('DELETE', '$path/3', body: list);
      backend.reply('PUT', '$path/order', body: list);

      for (final change in [
        () => source.getOptions(4),
        () => source.saveOption((
          restaurantId: 4,
          id: null,
          name: 'Tomate',
          isAvailable: null,
        )),
        () => source.saveOption((
          restaurantId: 4,
          id: 2,
          name: null,
          isAvailable: false,
        )),
        () => source.deleteOption((restaurantId: 4, id: 3)),
        () => source.orderOptions(const MenuOrder(restaurantId: 4, ids: [1])),
      ]) {
        expect((await change()).single.name, 'Tomate');
      }

      expect(backend.last('POST', path).json, {'name': 'Tomate'});
      expect(backend.last('PUT', '$path/2').json, {'is_available': false});
      expect(backend.last('PUT', '$path/order').json, {
        'ids': [1],
      });
    });

    test('switches an option without a word of its name', () async {
      backend.reply('PUT', '$options/2', body: menuOptionsJson([]));

      await source.saveOption((
        restaurantId: 4,
        id: 2,
        name: null,
        isAvailable: false,
      ));

      expect(backend.last('PUT', '$options/2').json, {'is_available': false});
    });

    test('says why it refuses', () async {
      backend.reply(
        'DELETE',
        '$categories/3',
        status: 409,
        body: failure('Cannot delete category with existing menu items.'),
      );

      await expectLater(
        source.deleteCategory((restaurantId: 4, id: 3)),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Cannot delete category with existing menu items.',
          ),
        ),
      );
    });

    test('not reached: the network failed', () async {
      backend.fail('GET', items, DioExceptionType.connectionError);

      await expectLater(
        source.getDishes((restaurantId: 4, id: 3)),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('between the pages and the server', () {
    const order = MenuOrder(restaurantId: 4, ids: [8, 3]);
    const category = CategoryDraft(restaurantId: 4, name: 'Boissons');
    const dish = MenuItemDraft(restaurantId: 4, categoryId: 3, name: 'Margherita');
    const ticks = DishTicks(
      restaurantId: 4,
      dishId: 21,
      ticks: {1: OptionState.no},
    );
    const row = (restaurantId: 4, id: 3);
    const query = ProductsQuery(restaurantId: 4);
    const option = (
      restaurantId: 4,
      id: null,
      name: 'Olives',
      isAvailable: null,
    );
    final pizzas = MenuCategoryModel.fromJson(menuCategoryJson());
    final margherita = MenuItemModel.fromJson(dishJson());
    final page = ProductsPage(
      products: [MenuItemModel.fromJson(productJson())],
      hasMore: true,
    );
    final olives = [MenuOptionModel.fromJson(menuOptionJson())];

    test('the repository passes each request on, and its answer', () async {
      final source = _MockSource();
      final repository = MenuRepositoryImpl(remoteDataSource: source);
      when(() => source.getCategories(4)).thenAnswer((_) async => [pizzas]);
      when(() => source.saveCategory(category)).thenAnswer((_) async => pizzas);
      when(() => source.deleteCategory(row)).thenAnswer((_) async {});
      when(() => source.orderCategories(order)).thenAnswer((_) async {});
      when(() => source.getDishes(row)).thenAnswer((_) async => [margherita]);
      when(() => source.getProducts(query)).thenAnswer((_) async => page);
      when(() => source.saveItem(dish)).thenAnswer((_) async => margherita);
      when(() => source.tickOptions(ticks)).thenAnswer((_) async {});
      when(() => source.deleteItem(row)).thenAnswer((_) async {});
      when(() => source.orderDishes(order)).thenAnswer((_) async {});
      when(() => source.getOptions(4)).thenAnswer((_) async => olives);
      when(() => source.saveOption(option)).thenAnswer((_) async => olives);
      when(() => source.deleteOption(row)).thenAnswer((_) async => olives);
      when(() => source.orderOptions(order)).thenAnswer((_) async => olives);

      T right<T>(Either<Failure, T> answer) =>
          answer.getOrElse(() => fail('refused'));

      expect(right(await repository.getCategories(4)), [pizzas]);
      expect(right(await repository.saveCategory(category)), pizzas);
      expect((await repository.deleteCategory(row)).isRight(), isTrue);
      expect((await repository.orderCategories(order)).isRight(), isTrue);
      expect(right(await repository.getDishes(row)), [margherita]);
      expect(right(await repository.getProducts(query)), page);
      expect(right(await repository.saveItem(dish)), margherita);
      expect((await repository.tickOptions(ticks)).isRight(), isTrue);
      expect((await repository.deleteItem(row)).isRight(), isTrue);
      expect((await repository.orderDishes(order)).isRight(), isTrue);
      expect(right(await repository.getOptions(4)), olives);
      expect(right(await repository.saveOption(option)), olives);
      expect(right(await repository.deleteOption(row)), olives);
      expect(right(await repository.orderOptions(order)), olives);
    });

    test('a refusal keeps the server\'s words, the network its own', () async {
      final source = _MockSource();
      final repository = MenuRepositoryImpl(remoteDataSource: source);
      when(() => source.getCategories(4)).thenAnswer(
        (_) async => throw const ServerException(message: 'Refusé'),
      );
      when(() => source.getOptions(4)).thenAnswer(
        (_) async => throw const NetworkException(message: 'No network'),
      );

      expect(
        await repository.getCategories(4),
        const Left<Failure, List<MenuCategory>>(ServerFailure('Refusé')),
      );
      expect(
        await repository.getOptions(4),
        const Left<Failure, List<MenuOption>>(NetworkFailure('No network')),
      );
    });

    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    /// A use case hands [parameter] to one method of the repository.
    void passes<T>(
      String name,
      Future<Either<Failure, T>> Function() method,
      Future<Either<Failure, T>> Function() useCase,
      T value,
    ) => test(name, () async {
      await expectPassThrough<T>(
        stub: (answer) => when(method).thenAnswer((_) async => answer),
        run: useCase,
        value: value,
        verifyForwarded: () => verify(method),
      );
    });

    passes(
      'reads the categories',
      () => repository.getCategories(4),
      () => GetMenuCategoriesUseCase(repository)(4),
      [pizzas],
    );
    passes(
      'saves a category',
      () => repository.saveCategory(category),
      () => SaveMenuCategoryUseCase(repository)(category),
      pizzas,
    );
    passes(
      'deletes a category',
      () => repository.deleteCategory(row),
      () => DeleteMenuCategoryUseCase(repository)(row),
      unit,
    );
    passes(
      'orders the categories',
      () => repository.orderCategories(order),
      () => OrderMenuCategoriesUseCase(repository)(order),
      unit,
    );
    passes(
      'reads the dishes of a category',
      () => repository.getDishes(row),
      () => GetDishesUseCase(repository)(row),
      [margherita],
    );
    passes(
      'reads a page of a store\'s products',
      () => repository.getProducts(query),
      () => GetProductsUseCase(repository)(query),
      page,
    );
    passes(
      'saves a dish or a product',
      () => repository.saveItem(dish),
      () => SaveMenuItemUseCase(repository)(dish),
      margherita,
    );
    passes(
      'ticks a dish\'s options',
      () => repository.tickOptions(ticks),
      () => TickDishOptionsUseCase(repository)(ticks),
      unit,
    );
    passes(
      'deletes a dish or a product',
      () => repository.deleteItem(row),
      () => DeleteMenuItemUseCase(repository)(row),
      unit,
    );
    passes(
      'orders the dishes',
      () => repository.orderDishes(order),
      () => OrderDishesUseCase(repository)(order),
      unit,
    );
    passes(
      'reads the options',
      () => repository.getOptions(4),
      () => GetMenuOptionsUseCase(repository)(4),
      olives,
    );
    passes(
      'saves an option',
      () => repository.saveOption(option),
      () => SaveMenuOptionUseCase(repository)(option),
      olives,
    );
    passes(
      'deletes an option',
      () => repository.deleteOption(row),
      () => DeleteMenuOptionUseCase(repository)(row),
      olives,
    );
    passes(
      'orders the options',
      () => repository.orderOptions(order),
      () => OrderMenuOptionsUseCase(repository)(order),
      olives,
    );
  });
}
