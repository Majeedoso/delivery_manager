import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_options_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_form.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_list_body.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_page.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A restaurant's options in one place, as its own app has them (the owner's
/// ask, 2026-12-30): each written once, then ticked on the dishes that take
/// it. A rename reaches every dish, a deletion takes the option off them all,
/// and the order here is the order on every dish. One switched off is offered
/// on none of them until it is switched on again, its ticks kept (the owner's
/// ask, 2026-12-31).
///
/// Its ingredients have the same page (the owner's ask, 2027-01-01), where one
/// switched off stops the dishes made with it: customers cannot order them.
class MenuOptionsScreen extends StatefulWidget {
  final bool isIngredients;

  const MenuOptionsScreen({super.key, this.isIngredients = false});

  @override
  State<MenuOptionsScreen> createState() => _MenuOptionsScreenState();
}

class _MenuOptionsScreenState extends State<MenuOptionsScreen> {
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _add(const LoadMenuListEvent());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add(MenuListEvent event) => context.read<MenuOptionsBloc>().add(event);

  void _addOption() {
    final name = _name.text.trim();
    if (name.isNotEmpty) _add(SaveOptionEvent(name: name));
  }

  Future<void> _rename(MenuOption option) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) =>
          _RenameDialog(name: option.name, isIngredient: widget.isIngredients),
    );
    if (!mounted || name == null || name.isEmpty || name == option.name) return;
    _add(SaveOptionEvent(id: option.id, name: name));
  }

  void _delete(MenuOption option) {
    final l10n = AppLocalizations.of(context)!;
    MenuDeletion(
      title: widget.isIngredients ? l10n.deleteIngredient : l10n.deleteOption,
      question: widget.isIngredients
          ? l10n.deleteIngredientQuestion(option.name, option.dishes)
          : l10n.deleteOptionQuestion(option.name, option.dishes),
      onConfirmed: () => _add(DeleteMenuRowEvent(option.id)),
    ).ask(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: menuAppBar(
        context,
        widget.isIngredients ? l10n.ingredients : l10n.menuOptions,
      ),
      body: Column(
        children: [
          BlocConsumer<MenuOptionsBloc, MenuListState<MenuOption>>(
            // The field empties once the option is in the list
            listenWhen: (before, now) => before.isSaving && !now.isSaving,
            listener: (context, state) {
              final typed = _name.text.trim();
              if (state.actionFailure == null &&
                  state.rows.any((option) => option.name == typed)) {
                _name.clear();
              }
            },
            builder: (context, state) => state.status == MenuListStatus.loaded
                ? _addField(l10n, state.isSaving)
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: MenuListBody<MenuOptionsBloc, MenuOption>(
              emptyText: widget.isIngredients
                  ? l10n.ingredientsEmpty
                  : l10n.optionsEmpty,
              card: (option, index, isSaving) => _OptionTile(
                option: option,
                isIngredient: widget.isIngredients,
                index: index,
                isSaving: isSaving,
                onSwitched: (isOn) => _add(SwitchMenuRowEvent(option.id, isOn)),
                onRename: () => _rename(option),
                onDelete: () => _delete(option),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addField(AppLocalizations l10n, bool isSaving) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('menuOptions.new'),
            controller: _name,
            maxLength: 100,
            decoration: InputDecoration(
              labelText: widget.isIngredients
                  ? l10n.ingredientName
                  : l10n.optionName,
              counterText: '',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: isSaving ? null : (_) => _addOption(),
          ),
        ),
        Semantics(
          identifier: 'menuOptions.add',
          container: true,
          child: IconButton(
            tooltip: widget.isIngredients ? l10n.addIngredient : l10n.addOption,
            icon: Icon(
              Icons.add_circle,
              color: Theme.of(context).colorScheme.primary,
              size: 32,
            ),
            onPressed: isSaving ? null : _addOption,
          ),
        ),
      ],
    ),
  );
}

class _OptionTile extends StatelessWidget {
  final MenuOption option;
  final bool isIngredient;
  final int index;
  final bool isSaving;
  final ValueChanged<bool> onSwitched;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  const _OptionTile({
    required this.option,
    required this.isIngredient,
    required this.index,
    required this.isSaving,
    required this.onSwitched,
    required this.onRename,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    final offStyle = TextStyle(color: error, fontWeight: FontWeight.w600);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 4),
        // The handle has its own room around it
        horizontalTitleGap: 0,
        leading: ReorderableDragStartListener(
          index: index,
          enabled: !isSaving,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(Icons.drag_handle),
          ),
        ),
        title: Text(option.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.optionUsedBy(option.dishes)),
            if (!option.isAvailable)
              isIngredient && option.dishes > 0
                  ? Text(l10n.ingredientOff(option.dishes), style: offStyle)
                  // One word, never broken in two on a small phone
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.itemUnavailable, style: offStyle),
                    ),
          ],
        ),
        onTap: isSaving ? null : onRename,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              identifier: 'menuOptions.on.${option.id}',
              container: true,
              label: l10n.itemAvailable,
              child: Switch(
                value: option.isAvailable,
                onChanged: isSaving ? null : onSwitched,
              ),
            ),
            IconButton(
              tooltip: isIngredient ? l10n.deleteIngredient : l10n.deleteOption,
              icon: Icon(Icons.delete_outline, color: error),
              onPressed: isSaving ? null : onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// Closes with the name written.
class _RenameDialog extends StatefulWidget {
  final String name;
  final bool isIngredient;

  const _RenameDialog({required this.name, required this.isIngredient});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop(_name.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(
        widget.isIngredient ? l10n.renameIngredient : l10n.renameOption,
      ),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 100,
        decoration: InputDecoration(
          labelText: widget.isIngredient
              ? l10n.ingredientName
              : l10n.optionName,
          counterText: '',
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _close(),
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(onPressed: _close, child: Text(l10n.save)),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
