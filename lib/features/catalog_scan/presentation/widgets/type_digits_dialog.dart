import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// For bars the camera cannot read: it closes with the barcode of the digits
/// typed, as the catalog keeps it.
class TypeDigitsDialog extends StatefulWidget {
  const TypeDigitsDialog({super.key});

  @override
  State<TypeDigitsDialog> createState() => _TypeDigitsDialogState();
}

class _TypeDigitsDialogState extends State<TypeDigitsDialog> {
  final _digits = TextEditingController();
  bool _isWrong = false;

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  void _search() {
    final barcode = cleanBarcode(_digits.text);
    if (barcode == null) {
      setState(() => _isWrong = true);
    } else {
      Navigator.of(context).pop(barcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.typeDigits),
      content: TextField(
        controller: _digits,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          helperText: l10n.barcodeHint,
          errorText: _isWrong ? l10n.barcodeNotRight : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          if (_isWrong) setState(() => _isWrong = false);
        },
        onSubmitted: (_) => _search(),
      ),
      actions: [
        EqualButtonRow(
          children: [
            FilledButton(onPressed: _search, child: Text(l10n.search)),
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
