import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_categories_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_list_body.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_row_card.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tell_owner_button.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A restaurant's menu in the manager's hands (the owner's ask, 2026-12-30):
/// its categories. A tap on one opens its dishes, the + adds one; the app
/// bar opens the restaurant's options and its ingredients, and writes to its
/// owner.
class MenuCategoriesScreen extends StatefulWidget {
  final Place place;

  const MenuCategoriesScreen({super.key, required this.place});

  @override
  State<MenuCategoriesScreen> createState() => _MenuCategoriesScreenState();
}

class _MenuCategoriesScreenState extends State<MenuCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<MenuCategoriesBloc>().add(const LoadMenuListEvent());

  /// The page opened over the list may have changed it.
  Future<void> _open(String route, Object arguments) async {
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final restaurantId = widget.place.id;

    return Scaffold(
      appBar: menuAppBar(
        context,
        widget.place.name,
        actions: [
          Semantics(
            identifier: 'menu.options',
            container: true,
            child: IconButton(
              tooltip: l10n.menuOptions,
              icon: const Icon(Icons.tune),
              onPressed: () => _open(AppRoutes.menuOptions, restaurantId),
            ),
          ),
          Semantics(
            identifier: 'menu.ingredients',
            container: true,
            child: IconButton(
              tooltip: l10n.ingredients,
              icon: const Icon(Icons.egg_outlined),
              onPressed: () => _open(AppRoutes.menuIngredients, restaurantId),
            ),
          ),
          TellOwnerButton(placeId: restaurantId),
        ],
      ),
      floatingActionButton: MenuAddButton(
        tooltip: l10n.addCategory,
        onPressed: () => _open(AppRoutes.menuCategory, (
          restaurantId: restaurantId,
          category: null,
        )),
      ),
      body: MenuListBody<MenuCategoriesBloc, MenuCategory>(
        emptyText: l10n.menuEmpty,
        card: (category, index, isSaving) => MenuRowCard(
          id: category.id,
          name: category.name,
          photoUrl: category.photoUrl,
          icon: Icons.restaurant_menu,
          details: l10n.categoryDishes(
            category.dishes,
            category.availableDishes,
          ),
          isOn: category.isShown,
          switchLabel: l10n.categoryShown,
          offText: l10n.categoryHidden,
          index: index,
          isSaving: isSaving,
          onTap: () => _open(AppRoutes.categoryDishes, (
            restaurantId: restaurantId,
            category: category,
          )),
          onSwitched: (isOn) => context.read<MenuCategoriesBloc>().add(
            SwitchMenuRowEvent(category.id, isOn),
          ),
        ),
      ),
    );
  }
}
