import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

/// A restaurant's options or its ingredients ([state]) in a dropdown list of a
/// dish's form, each with its box to tick. The list stays open meanwhile, and
/// its button shows its hint alone.
class TickDropdown extends StatefulWidget {
  final String identifier;
  final MenuListState<MenuOption> state;
  final String label;
  final String hint;

  /// Said while the restaurant has none.
  final String emptyText;

  /// Asked again after each tap, while the list is still open.
  final bool Function(MenuOption option) isTicked;
  final ValueChanged<MenuOption> onToggled;

  /// Ticks or unticks them all: a box of its own over the others, if given.
  final VoidCallback? onAllToggled;
  final VoidCallback onRetry;

  const TickDropdown({
    super.key,
    required this.identifier,
    required this.state,
    required this.label,
    required this.hint,
    required this.emptyText,
    required this.isTicked,
    required this.onToggled,
    this.onAllToggled,
    required this.onRetry,
  });

  @override
  State<TickDropdown> createState() => _TickDropdownState();
}

class _TickDropdownState extends State<TickDropdown> {
  /// Counts the ticks and unticks: the open list is a page of its own, which
  /// the form does not draw again.
  final _tickChanges = ValueNotifier(0);

  @override
  void dispose() {
    _tickChanges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;

    return switch (state.status) {
      MenuListStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),
      MenuListStatus.error => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ErrorMessageMapper.getUserFriendlyMessage(state.errorMessage, l10n),
          ),
          TextButton(onPressed: widget.onRetry, child: Text(l10n.retry)),
        ],
      ),
      MenuListStatus.loaded when state.rows.isEmpty => Text(widget.emptyText),
      MenuListStatus.loaded => _list(context, state.rows),
    };
  }

  Widget _list(BuildContext context, List<MenuOption> options) {
    final theme = Theme.of(context);
    final onAllToggled = widget.onAllToggled;
    final items = [
      if (onAllToggled != null)
        _row(
          value: 0, // No option's id
          name: AppLocalizations.of(context)!.selectAll,
          style: theme.textTheme.titleSmall,
          isTicked: () => options.every(widget.isTicked)
              ? true
              : options.any(widget.isTicked)
              ? null
              : false,
          onTap: onAllToggled,
        ),
      for (final option in options)
        _row(
          value: option.id,
          name: option.name,
          style: theme.textTheme.bodyMedium,
          isTicked: () => widget.isTicked(option),
          onTap: () => widget.onToggled(option),
        ),
    ];

    return Semantics(
      identifier: widget.identifier,
      container: true,
      child: DropdownButtonFormField2<int>(
        isExpanded: true,
        decoration: InputDecoration(
          labelText: widget.label,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: const OutlineInputBorder(),
        ),
        // The field's line is 24 px high whatever the letters: they shrink
        // into it, or their foot is cut
        hint: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.hint)),
        selectedItemBuilder: (_) => [for (final _ in items) const SizedBox()],
        onChanged: (_) {},
        items: items,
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
          onTap: () {
            onTap();
            _tickChanges.value++;
          },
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
}
