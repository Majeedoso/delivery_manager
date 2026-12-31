import 'dart:math';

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
/// owner's ask, 2026-12-30): ticked in a list that stays open meanwhile, one by
/// one or all at once, and each ticked one with how the dish comes with it, two
/// on a row. The list itself is written on the options' page, opened from the
/// menu's page alone (the owner's word, 2026-12-31).
class DishOptionsPicker extends StatefulWidget {
  /// The options ticked: the form's own map, which the open list reads again
  /// at each tick.
  final Map<int, OptionState> ticks;

  /// An option ticked or changed; with no state, taken off.
  final void Function(int id, OptionState? state) onTicked;

  const DishOptionsPicker({
    super.key,
    required this.ticks,
    required this.onTicked,
  });

  @override
  State<DishOptionsPicker> createState() => _DishOptionsPickerState();
}

class _DishOptionsPickerState extends State<DishOptionsPicker> {
  /// Counts the ticks and unticks: the open list is a page of its own, which
  /// the form does not draw again.
  final _tickChanges = ValueNotifier(0);

  @override
  void dispose() {
    _tickChanges.dispose();
    super.dispose();
  }

  bool _isTicked(MenuOption option) => widget.ticks.containsKey(option.id);

  void _toggle(MenuOption option) {
    widget.onTicked(option.id, _isTicked(option) ? null : OptionState.normal);
    _tickChanges.value++;
  }

  /// Ticks them all, each already ticked staying as it comes; none when all
  /// are ticked.
  void _toggleAll(List<MenuOption> options) {
    final isAll = options.every(_isTicked);
    for (final option in options) {
      if (isAll || !_isTicked(option)) {
        widget.onTicked(option.id, isAll ? null : OptionState.normal);
      }
    }
    _tickChanges.value++;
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
        ],
      ),
    );
  }

  /// All the options, each with its box, under the box of them all; the button
  /// shows its hint alone.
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
        selectedItemBuilder: (_) => [
          const SizedBox(),
          for (final _ in options) const SizedBox(),
        ],
        onChanged: (_) {},
        items: [
          _row(
            value: 0, // No option's id
            name: l10n.selectAll,
            style: theme.textTheme.titleSmall,
            isTicked: () => options.every(_isTicked)
                ? true
                : options.any(_isTicked)
                ? null
                : false,
            onTap: () => _toggleAll(options),
          ),
          for (final option in options)
            _row(
              value: option.id,
              name: option.name,
              style: theme.textTheme.bodyMedium,
              isTicked: () => _isTicked(option),
              onTap: () => _toggle(option),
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

  /// A box of the list, with a dash when [isTicked] is null (some are).
  DropdownMenuItem<int> _row({
    required int value,
    required String name,
    required TextStyle? style,
    required bool? Function() isTicked,
    required VoidCallback onTap,
  }) => DropdownMenuItem(
    value: value,
    // Never the field's value: its own tap ticks it, the list stays
    enabled: false,
    child: ValueListenableBuilder(
      valueListenable: _tickChanges,
      builder: (context, _, _) {
        final colors = Theme.of(context).colorScheme;
        final ticked = isTicked();
        return InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  switch (ticked) {
                    true => Icons.check_box,
                    false => Icons.check_box_outline_blank,
                    null => Icons.indeterminate_check_box,
                  },
                  color: ticked == false
                      ? colors.onSurfaceVariant
                      : colors.primary,
                ),
                const SizedBox(width: 12),
                // One line a row, as in the app's other lists: a longer name
                // shrinks into it
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(name, style: style),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  /// Two boxes a row on the smallest phone, as many as fit on a larger screen.
  double _boxWidth(double row) {
    final perRow = max(2, (row + 8) ~/ (150 + 8));
    return ((row + 8) / perRow - 8).floorToDouble();
  }

  List<Widget> _ticked(BuildContext context, List<MenuOption> options) {
    final ticked = [
      for (final option in options)
        if (widget.ticks[option.id] case final state?) (option, state),
    ];
    if (ticked.isEmpty) return const [];
    return [
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context)!.dishOptionsCaption),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (option, state) in ticked)
              SizedBox(
                key: ValueKey(option.id),
                width: _boxWidth(constraints.maxWidth),
                child: _TickedOption(
                  name: option.name,
                  state: state,
                  onChanged: (state) => widget.onTicked(option.id, state),
                ),
              ),
          ],
        ),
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
    required this.name,
    required this.state,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          SegmentedButton<OptionState>(
            segments: [
              for (final (value, label) in [
                (OptionState.no, l10n.optionNo),
                (OptionState.normal, l10n.optionNormal),
                (OptionState.extra, l10n.optionExtra),
              ])
                ButtonSegment(
                  value: value,
                  // On the narrowest phones the words shrink, never cut
                  label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
                ),
            ],
            // The three share the width of the box
            expandedInsets: EdgeInsets.zero,
            selected: {state},
            showSelectedIcon: false,
            onSelectionChanged: (chosen) => onChanged(chosen.single),
            // Small, so that two ticked options at least stand on a row
            style: ButtonStyle(
              textStyle: WidgetStatePropertyAll(
                theme.textTheme.labelSmall?.copyWith(fontSize: 12),
              ),
              visualDensity: const VisualDensity(horizontal: -4, vertical: -2),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
