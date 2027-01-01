import 'dart:io';

import 'package:clock/clock.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/menu/data/models/menu_models.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:dio/dio.dart';

abstract class BaseMenuRemoteDataSource {
  Future<List<MenuCategoryModel>> getCategories(int restaurantId);

  Future<MenuCategoryModel> saveCategory(CategoryDraft draft);

  Future<void> deleteCategory(MenuRef category);

  Future<void> orderCategories(MenuOrder order);

  Future<List<MenuItemModel>> getDishes(MenuRef category);

  Future<ProductsPage> getProducts(ProductsQuery query);

  Future<MenuItemModel> saveItem(MenuItemDraft draft);

  Future<void> tickOptions(DishTicks ticks);

  Future<void> deleteItem(MenuRef item);

  Future<void> orderDishes(MenuOrder order);

  Future<List<MenuOptionModel>> getOptions(int restaurantId);

  Future<List<MenuOptionModel>> saveOption(OptionDraft draft);

  Future<List<MenuOptionModel>> deleteOption(MenuRef option);

  Future<List<MenuOptionModel>> orderOptions(MenuOrder order);
}

/// A restaurant's menu, or a store's products, on the server's
/// `/manager/restaurants/{id}/…`: what its own app reads and writes, by the
/// same rules.
class MenuRemoteDataSource implements BaseMenuRemoteDataSource {
  final Dio dio;

  /// The server's word for one of the list its options' calls are about:
  /// `option` or `ingredient`.
  final String word;
  final LoggingService _logger;

  MenuRemoteDataSource({
    required this.dio,
    this.word = 'option',
    LoggingService? logger,
  }) : _logger = logger ?? LoggingService();

  @override
  Future<List<MenuCategoryModel>> getCategories(int restaurantId) => _every(
    ApiConstance.managerMenuCategoriesPath(restaurantId),
    MenuCategoryModel.fromJson,
  );

  @override
  Future<MenuCategoryModel> saveCategory(CategoryDraft draft) async =>
      MenuCategoryModel.fromJson(
        await _save(
          ApiConstance.managerMenuCategoriesPath(draft.restaurantId),
          draft.id,
          {
            'name': ?draft.name,
            'is_active': ?draft.isShown,
            if (draft.id == null) 'sort_order': _last(),
            if (draft.withoutPhoto) 'image': '',
          },
          draft.photo,
        ),
      );

  @override
  Future<void> deleteCategory(MenuRef category) => _send(
    'delete category ${category.id}',
    () => dio.delete(
      '${ApiConstance.managerMenuCategoriesPath(category.restaurantId)}'
      '/${category.id}',
    ),
  );

  @override
  Future<void> orderCategories(MenuOrder order) => _send(
    'order the categories',
    () => dio.put(
      '${ApiConstance.managerMenuCategoriesPath(order.restaurantId)}/order',
      data: {'ids': order.ids},
    ),
  );

  @override
  Future<List<MenuItemModel>> getDishes(MenuRef category) => _every(
    ApiConstance.managerMenuItemsPath(category.restaurantId),
    MenuItemModel.fromJson,
    {'category_id': category.id},
  );

  @override
  Future<ProductsPage> getProducts(ProductsQuery query) async {
    final path = ApiConstance.managerMenuItemsPath(query.restaurantId);
    final body = await _send(
      'get page ${query.page} of $path',
      () => dio.get(
        path,
        queryParameters: {
          'sort_by': 'id',
          'sort_order': 'desc',
          'page': query.page,
          'per_page': 10,
          if (query.search.isNotEmpty) 'search': query.search,
        },
      ),
    );
    return ProductsPage(
      products: [
        for (final row in body['data'] as List)
          MenuItemModel.fromJson(row as Map<String, dynamic>),
      ],
      hasMore: query.page < (body['pagination']['last_page'] as int),
    );
  }

  @override
  Future<MenuItemModel> saveItem(MenuItemDraft draft) async =>
      MenuItemModel.fromJson(
        await _save(
          ApiConstance.managerMenuItemsPath(draft.restaurantId),
          draft.id,
          {
            if (draft.categoryId case final id?) ...{
              'category_id': id,
              'sort_order': _last(),
            },
            'name': ?draft.name,
            'price': ?draft.price,
            'preparation_time_minutes': ?draft.preparationMinutes,
            'is_available': ?draft.isAvailable,
            'ingredients': ?draft.ingredients,
            'search_keywords': ?draft.searchKeywords,
            'unit': ?draft.unit?.name,
            'portion_grams': ?draft.portionGrams,
            if (draft.weightGrams case final grams?)
              'weight_grams': grams == MenuItemDraft.notWeighed ? null : grams,
            if (draft.storeCategoryId case final id?)
              'store_category_id': id == MenuItemDraft.otherProducts
                  ? null
                  : id,
            'barcode': ?draft.barcode,
            'catalog_product_id': ?draft.catalogProductId,
            if (draft.withoutPhoto) 'image': '',
          },
          draft.photo,
        ),
      );

  @override
  Future<void> tickOptions(DishTicks ticks) => _send(
    'tick the options of dish ${ticks.dishId}',
    () => dio.put(
      '${ApiConstance.managerMenuItemsPath(ticks.restaurantId)}'
      '/${ticks.dishId}/options',
      data: {
        'options': [
          for (final MapEntry(key: id, value: state) in ticks.ticks.entries)
            {'option_id': id, 'default_state': state.name},
        ],
      },
    ),
  );

  @override
  Future<void> deleteItem(MenuRef item) => _send(
    'delete dish ${item.id}',
    () => dio.delete(
      '${ApiConstance.managerMenuItemsPath(item.restaurantId)}/${item.id}',
    ),
  );

  @override
  Future<void> orderDishes(MenuOrder order) => _send(
    'order the dishes',
    () => dio.put(
      '${ApiConstance.managerMenuItemsPath(order.restaurantId)}/order',
      data: {'category_id': order.categoryId, 'ids': order.ids},
    ),
  );

  @override
  Future<List<MenuOptionModel>> getOptions(int restaurantId) => _options(
    'get the options',
    () => dio.get(ApiConstance.managerMenuOptionsPath(restaurantId, word)),
  );

  @override
  Future<List<MenuOptionModel>> saveOption(OptionDraft draft) {
    final path = ApiConstance.managerMenuOptionsPath(draft.restaurantId, word);
    final fields = {
      'name': ?draft.name,
      'is_available': ?draft.isAvailable,
    };
    return _options(
      'save option ${draft.id ?? 'new'}',
      () => draft.id == null
          ? dio.post(path, data: fields)
          : dio.put('$path/${draft.id}', data: fields),
    );
  }

  @override
  Future<List<MenuOptionModel>> deleteOption(MenuRef option) => _options(
    'delete option ${option.id}',
    () => dio.delete(
      '${ApiConstance.managerMenuOptionsPath(option.restaurantId, word)}'
      '/${option.id}',
    ),
  );

  @override
  Future<List<MenuOptionModel>> orderOptions(MenuOrder order) => _options(
    'order the options',
    () => dio.put(
      '${ApiConstance.managerMenuOptionsPath(order.restaurantId, word)}/order',
      data: {'ids': order.ids},
    ),
  );

  /// A place after every row numbered before now: a drag numbers a list from
  /// 1, and a menu typed from paper keeps its order.
  static int _last() => clock.now().difference(DateTime(2026)).inSeconds;

  /// Every page of a list: only a whole one can be ordered.
  Future<List<T>> _every<T>(
    String path,
    T Function(Map<String, dynamic> row) read, [
    Map<String, dynamic> filter = const {},
  ]) async {
    final rows = <T>[];
    var lastPage = 1;
    for (var page = 1; page <= lastPage; page++) {
      final body = await _send(
        'get page $page of $path',
        () => dio.get(
          path,
          queryParameters: {...filter, 'page': page, 'per_page': 100},
        ),
      );
      rows.addAll([
        for (final row in body['data'] as List)
          read(row as Map<String, dynamic>),
      ]);
      lastPage = body['pagination']['last_page'] as int;
    }
    return rows;
  }

  /// The whole list of options, which every change of it answers.
  Future<List<MenuOptionModel>> _options(
    String request,
    Future<Response> Function() send,
  ) async => [
    for (final option
        in (await _send(request, send))['data']['${word}s'] as List)
      MenuOptionModel.fromJson(option as Map<String, dynamic>),
  ];

  /// Adds a row to the list at [path], or changes the row [id]: in JSON, or
  /// in a form when it comes with a photo.
  Future<Map<String, dynamic>> _save(
    String path,
    int? id,
    Map<String, dynamic> fields,
    File? photo,
  ) async {
    final address = id == null ? path : '$path/$id';
    final body = await _send('save $address', () async {
      if (photo == null) {
        return id == null
            ? dio.post(address, data: fields)
            : dio.put(address, data: fields);
      }
      final form = {
        // PHP reads a form's file from a POST only
        if (id != null) '_method': 'PUT',
        ..._flat(fields),
      };
      return dio.post(
        address,
        data: FormData.fromMap({
          ...form,
          'image': await MultipartFile.fromFile(
            photo.path,
            filename: photo.uri.pathSegments.last,
          ),
        }),
        // A form is read once: RetryInterceptor builds it again from this
        options: Options(
          extra: {
            'originalData': {...form, 'image': photo},
          },
        ),
      );
    });
    return body['data'] as Map<String, dynamic>;
  }

  /// [fields] as a form writes them: a switch is a 1 or a 0, a list one field
  /// for each word, and nothing, or an empty list, an empty field, which
  /// empties it.
  static Map<String, dynamic> _flat(Map<String, dynamic> fields) => {
    for (final MapEntry(:key, :value) in fields.entries)
      ...switch (value) {
        bool() => {key: value ? 1 : 0},
        null || [] => {key: ''},
        List() => {
          for (final (index, word) in value.indexed) '$key[$index]': word,
        },
        _ => {key: value},
      },
  };

  /// An answer's body, or what a failed request tells the manager: the
  /// server's reason, or that the network failed ([requestFailureOf]).
  Future<dynamic> _send(
    String request,
    Future<Response> Function() send,
  ) async {
    try {
      return (await send()).data;
    } catch (error) {
      _logger.error('MenuRemoteDataSource: $request failed', error: error);
      throw requestFailureOf(error);
    }
  }
}
