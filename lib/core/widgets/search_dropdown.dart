import 'package:delivery_manager/core/utils/search_text.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

/// A list one thing is chosen from, with a search at its top (the owner's ask,
/// 2026-12-27).
class SearchDropdown extends StatefulWidget {
  /// Names the field, and with `.search` its search, for the tests on a phone.
  final String identifier;
  final String label;
  final int? chosen;

  /// What there is to choose, in order: each id with its name.
  final Map<int?, String> choices;

  /// The ones that stay in the list whatever is searched.
  final Set<int?> alwaysShown;

  /// Null while nothing can be chosen.
  final ValueChanged<int?>? onChosen;
  final FormFieldValidator<int?>? validator;

  const SearchDropdown({
    super.key,
    required this.identifier,
    required this.label,
    required this.chosen,
    required this.choices,
    required this.onChosen,
    this.alwaysShown = const {},
    this.validator,
  });

  @override
  State<SearchDropdown> createState() => _SearchDropdownState();
}

class _SearchDropdownState extends State<SearchDropdown> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      identifier: widget.identifier,
      container: true,
      child: DropdownButtonFormField2<int?>(
        key: ValueKey(widget.identifier),
        value: widget.choices.containsKey(widget.chosen) ? widget.chosen : null,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: widget.label,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final MapEntry(key: id, value: name) in widget.choices.entries)
            DropdownMenuItem(
              value: id,
              // A row of the list has one line: a longer name shrinks into it
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
            ),
        ],
        onChanged: widget.onChosen,
        validator: widget.validator,
        onMenuStateChange: (isOpen) {
          if (isOpen) _search.clear();
        },
        dropdownStyleData: DropdownStyleData(
          maxHeight: 400,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        dropdownSearchData: DropdownSearchData(
          searchController: _search,
          searchInnerWidgetHeight: 72,
          searchInnerWidget: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Semantics(
              identifier: '${widget.identifier}.search',
              container: true,
              child: TextField(
                key: ValueKey('${widget.identifier}.search'),
                controller: _search,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: AppLocalizations.of(context)!.search,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ),
          searchMatchFn: (item, typed) =>
              widget.alwaysShown.contains(item.value) ||
              searchText(
                widget.choices[item.value] ?? '',
              ).contains(searchText(typed)),
        ),
      ),
    );
  }
}
