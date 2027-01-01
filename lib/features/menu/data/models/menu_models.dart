import 'package:delivery_manager/core/config/app_config.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';

class MenuCategoryModel extends MenuCategory {
  const MenuCategoryModel({
    required super.id,
    required super.name,
    super.photoUrl,
    super.isShown,
    super.dishes,
    super.availableDishes,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) =>
      MenuCategoryModel(
        id: json['id'] as int,
        name: json['name'] as String,
        photoUrl: _photoOf(json),
        isShown: json['is_active'] as bool,
        dishes: json['menu_items_count'] as int,
        availableDishes: json['available_menu_items_count'] as int,
      );
}

class MenuItemModel extends MenuItem {
  const MenuItemModel({
    required super.id,
    required super.categoryId,
    required super.name,
    required super.price,
    super.photoUrl,
    super.isAvailable,
    super.preparationMinutes,
    super.ingredients,
    super.missingIngredients,
    super.searchKeywords,
    super.options,
    super.portionGrams,
    super.weightGrams,
    super.storeCategoryId,
    super.barcode,
  });

  /// The answer to a save leaves out some of these: the list is read again.
  factory MenuItemModel.fromJson(Map<String, dynamic> json) => MenuItemModel(
    id: json['id'] as int,
    categoryId: json['category_id'] as int,
    name: json['name'] as String,
    price: json['price'] as int,
    photoUrl: _photoOf(json),
    isAvailable: json['is_available'] as bool,
    preparationMinutes: json['preparation_time_minutes'] as int,
    ingredients: _words(json['ingredients']),
    missingIngredients: _words(json['missing_ingredients']),
    searchKeywords: _words(json['search_keywords']),
    options: {
      for (final option in json['options'] as List? ?? const [])
        option['restaurant_option_id'] as int:
            OptionState.values.asNameMap()[option['default_state']] ??
            OptionState.normal,
    },
    portionGrams: json['portion_grams'] as int?,
    weightGrams: json['weight_grams'] as int?,
    storeCategoryId: json['store_category_id'] as int?,
    barcode: json['barcode'] as String?,
  );

  static List<String> _words(Object? words) => [
    for (final word in words as List? ?? const []) '$word',
  ];
}

class MenuOptionModel extends MenuOption {
  const MenuOptionModel({
    required super.id,
    required super.name,
    super.dishes,
    super.isAvailable,
  });

  factory MenuOptionModel.fromJson(Map<String, dynamic> json) =>
      MenuOptionModel(
        id: json['id'] as int,
        name: json['name'] as String,
        dishes: json['dishes_count'] as int,
        // Not sent by a server from before the switch
        isAvailable: json['is_available'] as bool? ?? true,
      );
}

/// A category's uploaded photo comes without the server's address.
String? _photoOf(Map<String, dynamic> json) {
  final url = json['image']['url'] as String?;
  return url != null && url.startsWith('/') ? '${AppConfig.hostUrl}$url' : url;
}
