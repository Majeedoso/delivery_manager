import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The restaurant's options on a dish's form, as its own app has them (the
/// owner's ask, 2026-12-30): ticked in a list that stays open meanwhile, and
/// each ticked one with how the dish comes with it, side by side. The list
/// itself is written on the options' page.
class DishOptionsPicker extends StatelessWidget {
  final int restaurantId;

  /// The options ticked: the form's own map, which the open list reads again
  /// at each tick.
  final Map<int, OptionState> ticks;

  /// An option ticked or changed; with no state, taken off.
  final void Function(int id, OptionState? state) onTicked;

  const DishOptionsPicker({
    super.key,
    required this.restaurantId,
    required this.ticks,
    required this.onTicked,
  });

  Future<void> _manage(BuildContext context) async {
    // The field typed in last would get the focus back on return
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.menuOptions, arguments: restaurantId);
    if (context.mounted) {
      context.read<MenuOptionsBloc>().add(const LoadMenuListEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<MenuOptionsBloc, MenuListState<MenuOption>>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...switch (state.status) {
            MenuListStatus.loading => const [
              Center(child: CircularProgressIndicator()),
            ],
            MenuListStatus.error => [
              Text(
                ErrorMessageMapper.getUserFriendlyMessage(
                  state.errorMessage,
                  l10n,
                ),
              ),
              TextButton(
                onPressed: () => context.read<MenuOptionsBloc>().add(
                  const LoadMenuListEvent(),
                ),
                child: Text(l10n.retry),
              ),
            ],
            MenuListStatus.loaded when state.rows.isEmpty => [
              Text(l10n.noOptionsYet),
            ],
            MenuListStatus.loaded => [
              _list(context, state.rows),
              ..._ticked(context, state.rows),
            ],
          },
          TextButton.icon(
            onPressed: () => _manage(context),
            icon: const Icon(Icons.tune),
            label: Text(l10n.manageOptions),
          ),
        ],
      ),
    );
  }

  /// All the options, each with its box; the button shows its hint alone.
  Widget _list(BuildContext context, List<MenuOption> options) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      identifier: 'dish.options',
      container: true,
      child: DropdownButtonFormField2<int>(
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l10n.menuOptions,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: const OutlineInputBorder(),
        ),
        // The field's line is 24 px high whatever the letters: they shrink
        // into it, or their foot is cut
        hint: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.chooseDishOptions),
        ),
        selectedItemBuilder: (_) => [for (final _ in options) const SizedBox()],
        onChanged: (_) {},
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option.id,
              // Never the field's value: its own tap ticks it, the list stays
              enabled: false,
              child: StatefulBuilder(
                builder: (context, redraw) {
                  final isTicked = ticks.containsKey(option.id);
                  return InkWell(
                    onTap: () {
                      onTicked(option.id, isTicked ? null : OptionState.normal);
                      redraw(() {});
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(
                            isTicked
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: isTicked
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          // One line a row, as in the app's other lists: a
                          // longer name shrinks into it
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                option.name,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
        dropdownStyleData: DropdownStyleData(
          maxHeight: 400,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(padding: EdgeInsets.zero),
      ),
    );
  }

  List<Widget> _ticked(BuildContext context, List<MenuOption> options) {
    final ticked = [
      for (final option in options)
        if (ticks[option.id] case final state?) (option, state),
    ];
    if (ticked.isEmpty) return const [];
    return [
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context)!.dishOptionsCaption),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (option, state) in ticked)
            _TickedOption(
              key: ValueKey(option.id),
              name: option.name,
              state: state,
              onChanged: (state) => onTicked(option.id, state),
            ),
        ],
      ),
    ];
  }
}

/// A ticked option: its name over how the dish comes with it.
class _TickedOption extends StatelessWidget {
  final String name;
  final OptionState state;
  final ValueChanged<OptionState> onChanged;

  const _TickedOption({
    super.key,
    required this.name,
    required this.state,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          SegmentedButton<OptionState>(
            segments: [
              ButtonSegment(value: OptionState.no, label: Text(l10n.optionNo)),
              ButtonSegment(
                value: OptionState.normal,
                label: Text(l10n.optionNormal),
              ),
              ButtonSegment(
                value: OptionState.extra,
                label: Text(l10n.optionExtra),
              ),
            ],
            selected: {state},
            showSelectedIcon: false,
            onSelectionChanged: (chosen) => onChanged(chosen.single),
            // Small, so that the ticked options go side by side
            style: ButtonStyle(
              textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium),
              visualDensity: const VisualDensity(horizontal: -4, vertical: -2),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
