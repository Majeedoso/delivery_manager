import 'package:delivery_manager/core/services/public_settings_service.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What one dish or product weighs (the owner's ask, 2026-12-31): an order goes
/// only to the drivers who can carry it. While the manager limits what they
/// carry, the server saves none without its weight; before, it may stay empty.
/// It is typed in grams or in kilograms, as chosen before it (the owner's ask,
/// 2027-01-01). The same file in the Restaurant, Store and Manager apps.
class WeightField extends StatefulWidget {
  /// The weight in grams, whichever unit it is typed in.
  final TextEditingController controller;

  /// What a product is sold by, always needed, and not what one weighs.
  final bool isPortion;

  const WeightField({
    super.key,
    required this.controller,
    this.isPortion = false,
  });

  @override
  State<WeightField> createState() => _WeightFieldState();
}

class _WeightFieldState extends State<WeightField> {
  /// The number in the field, in the unit chosen.
  final _typed = TextEditingController();
  bool _inKilograms = false;

  /// What the field says, in grams; no whole number when it says none.
  String get _grams {
    if (!_inKilograms) return _typed.text;
    final kilograms = double.tryParse(_typed.text.replaceAll(',', '.'));
    return kilograms == null ? '' : '${(kilograms * 1000).round()}';
  }

  @override
  void initState() {
    super.initState();
    _show();
    widget.controller.addListener(_onWritten);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onWritten);
    _typed.dispose();
    super.dispose();
  }

  /// By the page this time: a product chosen in the catalog, a form begun again.
  void _onWritten() {
    if (widget.controller.text != _grams) setState(_show);
  }

  void _show() {
    final grams = int.tryParse(widget.controller.text);
    if (grams != null) _inKilograms = grams >= 1000;
    _typed.text = switch (grams) {
      null => '',
      >= 1000 when grams % 1000 == 0 => '${grams ~/ 1000}',
      >= 1000 => '${grams / 1000}',
      _ => '$grams',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isRequired =
        widget.isPortion || sl<PublicSettingsService>().limitsWeight;
    // The server's own
    final mostKilograms = widget.isPortion ? 25 : 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              // "Next" on the keyboard goes on to the number
              child: Focus(
                canRequestFocus: false,
                descendantsAreTraversable: false,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.gramsAbbr)),
                    ButtonSegment(value: true, label: Text(l10n.kilogramsAbbr)),
                  ],
                  selected: {_inKilograms},
                  // The number stays: 5 typed, then "kg", is 5 kg
                  onSelectionChanged: (chosen) {
                    setState(() => _inKilograms = chosen.single);
                    widget.controller.text = _grams;
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _typed,
                autofocus: widget.isPortion && _typed.text.isEmpty,
                onChanged: (_) => widget.controller.text = _grams,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(_inKilograms ? '[0-9.,]' : '[0-9]'),
                  ),
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  labelText: isRequired
                      ? l10n.itemWeight
                      : l10n.itemWeightOptional,
                ),
                validator: (typed) {
                  if ((typed ?? '').isEmpty && !isRequired) return null;
                  final grams = int.tryParse(_grams) ?? 0;
                  return grams < 1 || grams > mostKilograms * 1000
                      ? l10n.itemWeightInvalid(mostKilograms)
                      : null;
                },
              ),
            ),
          ],
        ),
        // Under both: beside the buttons it has no room
        if (!widget.isPortion)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.itemWeightHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
