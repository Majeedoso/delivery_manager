import 'dart:math';

import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/tick_dropdown.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The restaurant's options on a dish's form, as its own app has them (the
/// owner's ask, 2026-12-30): ticked in a list that stays open meanwhile, one by
/// one or all at once, and each ticked one with how the dish comes with it, two
/// on a row. The list itself is written on the options' page, opened from the
/// menu's page alone (the owner's word, 2026-12-31).
class DishOptionsPicker extends StatelessWidget {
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

  bool _isTicked(MenuOption option) => ticks.containsKey(option.id);

  void _toggle(MenuOption option) =>
      onTicked(option.id, _isTicked(option) ? null : OptionState.normal);

  /// Ticks them all, each already ticked staying as it comes; none when all
  /// are ticked.
  void _toggleAll(List<MenuOption> options) {
    final isAll = options.every(_isTicked);
    for (final option in options) {
      if (isAll || !_isTicked(option)) {
        onTicked(option.id, isAll ? null : OptionState.normal);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<MenuOptionsBloc, MenuListState<MenuOption>>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TickDropdown(
            identifier: 'dish.options',
            state: state,
            label: l10n.menuOptions,
            hint: l10n.chooseDishOptions,
            emptyText: l10n.noOptionsYet,
            isTicked: _isTicked,
            onToggled: _toggle,
            onAllToggled: () => _toggleAll(state.rows),
            onRetry: () =>
                context.read<MenuOptionsBloc>().add(const LoadMenuListEvent()),
          ),
          ..._ticked(context, state.rows),
        ],
      ),
    );
  }

  /// Two boxes a row on the smallest phone, as many as fit on a larger screen.
  double _boxWidth(double row) {
    final perRow = max(2, (row + 8) ~/ (150 + 8));
    return ((row + 8) / perRow - 8).floorToDouble();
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
                  onChanged: (state) => onTicked(option.id, state),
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
