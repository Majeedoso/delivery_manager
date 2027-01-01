import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/dishes_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_list_body.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_row_card.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The dishes of a category of a restaurant's menu. A tap on one opens its
/// form, the + adds one, and the pencil edits the category itself.
class CategoryDishesScreen extends StatefulWidget {
  final int restaurantId;
  final MenuCategory category;

  const CategoryDishesScreen({
    super.key,
    required this.restaurantId,
    required this.category,
  });

  @override
  State<CategoryDishesScreen> createState() => _CategoryDishesScreenState();
}

class _CategoryDishesScreenState extends State<CategoryDishesScreen> {
  late MenuCategory _category = widget.category;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<DishesBloc>().add(const LoadMenuListEvent());

  Future<void> _openDish([MenuItem? dish]) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.dish,
      arguments: (
        restaurantId: widget.restaurantId,
        category: _category,
        dish: dish,
      ),
    );
    if (mounted) _load();
  }

  Future<void> _editCategory() async {
    final changed = await Navigator.of(context).pushNamed(
      AppRoutes.menuCategory,
      arguments: (restaurantId: widget.restaurantId, category: _category),
    );
    if (!mounted || changed is! ({MenuCategory? category})) return;
    if (changed.category case final category?) {
      setState(() => _category = category);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: menuAppBar(
        context,
        _category.name,
        actions: [
          IconButton(
            tooltip: l10n.editCategory,
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editCategory,
          ),
        ],
      ),
      floatingActionButton: MenuAddButton(
        tooltip: l10n.addDish,
        onPressed: _openDish,
      ),
      body: MenuListBody<DishesBloc, MenuItem>(
        emptyText: l10n.categoryEmpty,
        card: (dish, index, isSaving) => MenuRowCard(
          id: dish.id,
          name: dish.name,
          photoUrl: dish.photoUrl,
          icon: Icons.restaurant,
          // A number is never cut from its unit
          details:
              '${dish.price}\u00A0${l10n.currency} · '
              '${dish.preparationMinutes}\u00A0${l10n.minutesAbbr}',
          isOn: dish.isAvailable,
          switchLabel: l10n.itemAvailable,
          offText: l10n.itemUnavailable,
          stopText: dish.missingIngredients.isEmpty
              ? null
              : l10n.dishMissing(dish.missingIngredients.join(', ')),
          index: index,
          isSaving: isSaving,
          onTap: () => _openDish(dish),
          onSwitched: (isOn) => context.read<DishesBloc>().add(
            SwitchMenuRowEvent(dish.id, isOn),
          ),
        ),
      ),
    );
  }
}
