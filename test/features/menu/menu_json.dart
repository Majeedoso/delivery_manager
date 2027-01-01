/// A restaurant's menu as `/manager/restaurants/{id}/…` sends it to the
/// manager: the answers its own app gets (CategoryController,
/// MenuItemController, RestaurantOptionController and
/// RestaurantIngredientController).
library;

import '../../helpers/api_json.dart';

/// A category in its list. The server names an uploaded photo from
/// `/storage/` on, without its own address.
Map<String, dynamic> menuCategoryJson({
  int id = 3,
  String name = 'Pizzas',
  String? photo,
  bool active = true,
  int dishes = 12,
  int available = 10,
}) => {
  'id': id,
  'name': name,
  'description': null,
  'image': _imageJson(photo),
  'sort_order': 1,
  'is_active': active,
  'menu_items_count': dishes,
  'available_menu_items_count': available,
  'created_at': '2026-12-30T08:00:00.000000Z',
  'updated_at': '2026-12-30T08:00:00.000000Z',
};

/// A dish in its category's list, with its options as they are ticked on it.
Map<String, dynamic> dishJson({
  int id = 21,
  int categoryId = 3,
  String name = 'Margherita',
  int price = 450,
  String? photo,
  int minutes = 15,
  int? weight,
  bool available = true,
  List<String>? ingredients = const ['Tomate', 'Mozzarella'],
  List<String> missing = const [],
  List<String>? searchKeywords = const ['pizza'],
  Map<int, String> options = const {},
}) => {
  'id': id,
  'category_id': categoryId,
  'name': name,
  'price': price,
  'unit': 'piece',
  'portion_grams': null,
  'weight_grams': weight,
  'price_per_kg': null,
  'barcode': null,
  'catalog_product_id': null,
  'store_category_id': null,
  'formatted_price': '$price.00 DZD',
  'image': _imageJson(photo),
  'preparation_time_minutes': minutes,
  'formatted_preparation_time': '$minutes min',
  'is_available': available,
  'ingredients': ingredients,
  'missing_ingredients': missing,
  'search_keywords': searchKeywords,
  'nutritional_info': null,
  'sort_order': 1,
  'options': [
    for (final (i, option) in options.entries.indexed)
      {
        'id': 900 + i,
        'restaurant_option_id': option.key,
        'name': 'Option ${option.key}',
        'default_state': option.value,
        'sort_order': i,
      },
  ],
  'category': {'id': categoryId, 'name': 'Pizzas'},
};

/// A store's product: a row of the same list, sold by weight in portions of
/// [grams], or by the piece (null), in a category of the stores' own list.
Map<String, dynamic> productJson({
  int id = 51,
  String name = 'Semoule',
  int price = 60,
  int? grams = 500,
  int? storeCategoryId = 7,
  String? barcode = '6130001000017',
  String? photo,
  bool available = true,
}) => {
  ...dishJson(
    id: id,
    categoryId: 31,
    name: name,
    price: price,
    photo: photo,
    available: available,
    ingredients: null,
    searchKeywords: null,
  ),
  'unit': grams == null ? 'piece' : 'kg',
  'portion_grams': grams,
  'price_per_kg': grams == null ? null : price * 1000 ~/ grams,
  'barcode': barcode,
  'store_category_id': storeCategoryId,
  'category': {'id': 31, 'name': 'Épicerie'},
};

Map<String, dynamic> _imageJson(String? url) => {
  'url': url,
  'type': url == null ? null : 'jpg',
  'is_base64': false,
  'is_url': url != null,
};

/// A page of categories or dishes: the pages are beside the rows, not in them.
Map<String, dynamic> menuPageJson(
  List<Map<String, dynamic>> rows, {
  int page = 1,
  int lastPage = 1,
}) => {
  ...ok(rows),
  'pagination': {
    'current_page': page,
    'last_page': lastPage,
    'per_page': 100,
    'total': rows.length,
    'from': 1,
    'to': rows.length,
  },
};

/// One of the restaurant's options, written once and ticked on its dishes.
Map<String, dynamic> menuOptionJson({
  int id = 1,
  String name = 'Olives',
  int dishes = 2,
  bool isAvailable = true,
}) => {
  'id': id,
  'name': name,
  'is_available': isAvailable,
  'sort_order': id,
  'dishes_count': dishes,
};

/// The restaurant's whole list of options: what every change answers too. Its
/// ingredients come the same way, under their own [word].
Map<String, dynamic> menuOptionsJson(
  List<Map<String, dynamic>> options, {
  String word = 'option',
}) => ok({
  '${word}s': options,
  'pagination': {
    'current_page': 1,
    'last_page': 1,
    'per_page': 100,
    'total': options.length,
  },
});
