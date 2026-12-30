import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The camera at the start of a barcode's field (the owner's ask, 2026-12-27):
/// Google's own scanner opens over the app, reads the bars on the phone and
/// gives their digits (MainActivity). Closed without reading, it changes
/// nothing. Android only: elsewhere [forField] gives no button.
class ScanBarcodeButton extends StatefulWidget {
  final ValueChanged<String> onScanned;

  const ScanBarcodeButton._({required this.onScanned});

  static Widget? forField({required ValueChanged<String> onScanned}) =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? ScanBarcodeButton._(onScanned: onScanned)
      : null;

  @override
  State<ScanBarcodeButton> createState() => _ScanBarcodeButtonState();
}

class _ScanBarcodeButtonState extends State<ScanBarcodeButton> {
  static const _scanner = MethodChannel('delivery/barcode');

  /// A second tap would open a second scanner.
  bool _isOpen = false;

  Future<void> _scan() async {
    setState(() => _isOpen = true);
    String? digits;
    var failed = false;
    try {
      digits = await _scanner.invokeMethod<String>('scan');
    } on Exception {
      // No Google services, or the scanner is not downloaded yet
      failed = true;
    }
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (failed) {
      ErrorSnackBar.show(
        context,
        AppLocalizations.of(context)!.scannerUnavailable,
      );
    } else if (digits != null) {
      widget.onScanned(digits);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: 'barcode.scan',
    container: true,
    child: IconButton(
      tooltip: AppLocalizations.of(context)!.scanBarcode,
      icon: const Icon(Icons.photo_camera_outlined),
      onPressed: _isOpen ? null : _scan,
    ),
  );
}
