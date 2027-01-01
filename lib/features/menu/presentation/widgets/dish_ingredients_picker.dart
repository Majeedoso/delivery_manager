import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_ingredients_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tick_dropdown.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What a dish is made of, on its form, as the restaurant's own app has it (the
/// owner's ask, 2027-01-01): the restaurant's ingredients to tick in a dropdown
/// list, and the ticked ones under it. The list itself is written on the
/// ingredients' page. The names go with the dish: they show even when the list
/// cannot be read.
class DishIngredientsPicker extends StatelessWidget {
  /// The names ticked: the form's own set, which the open list reads again at
  /// each tick.
  final Set<String> ticked;
  final ValueChanged<String> onToggled;

  const DishIngredientsPicker({
    super.key,
    required this.ticked,
    required this.onToggled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return BlocBuilder<MenuIngredientsBloc, MenuListState<MenuOption>>(
      builder: (context, state) {
        final missing = [
          for (final ingredient in state.rows)
            if (!ingredient.isAvailable && ticked.contains(ingredient.name))
              ingredient.name,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TickDropdown(
              identifier: 'dish.ingredients',
              state: state,
              label: l10n.ingredients,
              hint: l10n.chooseDishIngredients,
              emptyText: l10n.noIngredientsYet,
              isTicked: (ingredient) => ticked.contains(ingredient.name),
              onToggled: (ingredient) => onToggled(ingredient.name),
              onRetry: () => context.read<MenuIngredientsBloc>().add(
                const LoadMenuListEvent(),
              ),
            ),
            if (ticked.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final name in ticked)
                    Chip(label: Text(name), onDeleted: () => onToggled(name)),
                ],
              ),
            ],
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.dishMissing(missing.join(', ')),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
