import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:equatable/equatable.dart';

/// A row of one of a place's lists: a category, a dish or a product, an option.
abstract class MenuRow extends Equatable {
  final int id;

  const MenuRow({required this.id});
}

/// A category of a restaurant's menu.
class MenuCategory extends MenuRow {
  final String name;
  final String? photoUrl;

  /// Whether customers see it.
  final bool isShown;
  final int dishes;
  final int availableDishes;

  const MenuCategory({
    required super.id,
    required this.name,
    this.photoUrl,
    this.isShown = true,
    this.dishes = 0,
    this.availableDishes = 0,
  });

  MenuCategory withShown(bool isShown) => MenuCategory(
    id: id,
    name: name,
    photoUrl: photoUrl,
    isShown: isShown,
    dishes: dishes,
    availableDishes: availableDishes,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    photoUrl,
    isShown,
    dishes,
    availableDishes,
  ];
}

/// How a dish comes with one of its options, unless the customer says
/// otherwise. The names are the server's.
enum OptionState { no, normal, extra }

/// A dish of a restaurant, or a product of a store.
class MenuItem extends MenuRow {
  final int categoryId;
  final String name;

  /// In whole dinars.
  final int price;
  final String? photoUrl;
  final bool isAvailable;
  final int preparationMinutes;
  final List<String> ingredients;

  /// Those its restaurant switched off: until they are back, customers cannot
  /// order the dish, whatever its own switch says.
  final List<String> missingIngredients;

  /// Other words a customer finds it by.
  final List<String> searchKeywords;

  /// The restaurant's options ticked on it, by their id.
  final Map<int, OptionState> options;

  /// A product sold by weight: the grams its [price] pays for. Null by the
  /// piece.
  final int? portionGrams;

  /// What one weighs, for a dish or a product by the piece; null for one not
  /// weighed yet.
  final int? weightGrams;

  /// A product's category among the stores' own; null for the other products.
  final int? storeCategoryId;
  final String? barcode;

  const MenuItem({
    required super.id,
    required this.categoryId,
    required this.name,
    required this.price,
    this.photoUrl,
    this.isAvailable = true,
    this.preparationMinutes = 0,
    this.ingredients = const [],
    this.missingIngredients = const [],
    this.searchKeywords = const [],
    this.options = const {},
    this.portionGrams,
    this.weightGrams,
    this.storeCategoryId,
    this.barcode,
  });

  MenuItem withAvailable(bool isAvailable) => MenuItem(
    id: id,
    categoryId: categoryId,
    name: name,
    price: price,
    photoUrl: photoUrl,
    isAvailable: isAvailable,
    preparationMinutes: preparationMinutes,
    ingredients: ingredients,
    missingIngredients: missingIngredients,
    searchKeywords: searchKeywords,
    options: options,
    portionGrams: portionGrams,
    weightGrams: weightGrams,
    storeCategoryId: storeCategoryId,
    barcode: barcode,
  );

  @override
  List<Object?> get props => [
    id,
    categoryId,
    name,
    price,
    photoUrl,
    isAvailable,
    preparationMinutes,
    ingredients,
    missingIngredients,
    searchKeywords,
    options,
    portionGrams,
    weightGrams,
    storeCategoryId,
    barcode,
  ];
}

/// One of the restaurant's options ("Olives"), or of its ingredients: written
/// once, ticked on its dishes.
class MenuOption extends MenuRow {
  final String name;

  /// How many dishes have it.
  final int dishes;

  /// Switched off while the restaurant is out of it: the dishes keep it.
  final bool isAvailable;

  const MenuOption({
    required super.id,
    required this.name,
    this.dishes = 0,
    this.isAvailable = true,
  });

  MenuOption withAvailable(bool isAvailable) => MenuOption(
    id: id,
    name: name,
    dishes: dishes,
    isAvailable: isAvailable,
  );

  @override
  List<Object?> get props => [id, name, dishes, isAvailable];
}

/// A row of a restaurant's menu, by its id.
typedef MenuRef = ({int restaurantId, int id});

/// Which of a store's products are asked for: those whose name holds [search],
/// 10 at a time.
class ProductsQuery extends Equatable {
  final int restaurantId;
  final String search;
  final int page;

  const ProductsQuery({
    required this.restaurantId,
    this.search = '',
    this.page = 1,
  });

  ProductsQuery nextPage() => ProductsQuery(
    restaurantId: restaurantId,
    search: search,
    page: page + 1,
  );

  @override
  List<Object?> get props => [restaurantId, search, page];
}

class ProductsPage extends Equatable {
  final List<MenuItem> products;
  final bool hasMore;

  const ProductsPage({required this.products, required this.hasMore});

  @override
  List<Object?> get props => [products, hasMore];
}

/// The rows of a list in their new order: all of them.
class MenuOrder extends Equatable {
  final int restaurantId;

  /// The category these dishes are of; null for the other lists.
  final int? categoryId;
  final List<int> ids;

  const MenuOrder({
    required this.restaurantId,
    this.categoryId,
    required this.ids,
  });

  @override
  List<Object?> get props => [restaurantId, categoryId, ids];
}

/// A category to add ([id] null) or to change. What is null stays as it is.
class CategoryDraft extends Equatable {
  final int restaurantId;
  final int? id;
  final String? name;
  final bool? isShown;

  /// A photo just taken or picked.
  final File? photo;

  /// The photo it had was removed.
  final bool withoutPhoto;

  const CategoryDraft({
    required this.restaurantId,
    this.id,
    this.name,
    this.isShown,
    this.photo,
    this.withoutPhoto = false,
  });

  @override
  List<Object?> get props => [
    restaurantId,
    id,
    name,
    isShown,
    photo?.path,
    withoutPhoto,
  ];
}

/// A dish or a product to add ([id] null) or to change. What is null stays as
/// it is.
class MenuItemDraft extends Equatable {
  /// The [storeCategoryId] of a product that is in none of them.
  static const otherProducts = 0;

  /// The [weightGrams] of one not weighed yet.
  static const notWeighed = 0;

  final int restaurantId;
  final int? id;

  /// The category a dish goes in, last of its dishes.
  final int? categoryId;
  final String? name;
  final int? price;
  final int? preparationMinutes;
  final bool? isAvailable;
  final List<String>? ingredients;
  final List<String>? searchKeywords;

  /// How a product is sold, with the weight its price pays for when it is by
  /// weight.
  final SaleUnit? unit;
  final int? portionGrams;

  /// What one weighs, for a dish or a product by the piece.
  final int? weightGrams;
  final int? storeCategoryId;

  /// '' for a product without one.
  final String? barcode;

  /// The catalog's product a new one is made from: its photo comes with it.
  final int? catalogProductId;

  /// A photo just taken or picked.
  final File? photo;

  /// The photo it had was removed.
  final bool withoutPhoto;

  const MenuItemDraft({
    required this.restaurantId,
    this.id,
    this.categoryId,
    this.name,
    this.price,
    this.preparationMinutes,
    this.isAvailable,
    this.ingredients,
    this.searchKeywords,
    this.unit,
    this.portionGrams,
    this.weightGrams,
    this.storeCategoryId,
    this.barcode,
    this.catalogProductId,
    this.photo,
    this.withoutPhoto = false,
  });

  @override
  List<Object?> get props => [
    restaurantId,
    id,
    categoryId,
    name,
    price,
    preparationMinutes,
    isAvailable,
    ingredients,
    searchKeywords,
    unit,
    portionGrams,
    weightGrams,
    storeCategoryId,
    barcode,
    catalogProductId,
    photo?.path,
    withoutPhoto,
  ];
}

/// All the options ticked on a dish, by their id.
class DishTicks extends Equatable {
  final int restaurantId;
  final int dishId;
  final Map<int, OptionState> ticks;

  const DishTicks({
    required this.restaurantId,
    required this.dishId,
    required this.ticks,
  });

  @override
  List<Object?> get props => [restaurantId, dishId, ticks];
}

/// An option to add ([id] null), to rename or to switch; what is null stays as
/// it is.
typedef OptionDraft = ({
  int restaurantId,
  int? id,
  String? name,
  bool? isAvailable,
});
