import 'dart:async';

import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/code_reader.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

/// The camera of Scan mode, which reads one product after the other. It goes
/// off while another page is open, while the app is away and after a minute
/// without use. Only what is inside its frame is read: the next product on the
/// shelf is out of it.
class ScanCamera extends StatefulWidget {
  /// False while the phone's camera takes a photo.
  final bool isOn;

  /// False while a product waits for its answer.
  final bool isReading;

  /// A barcode that counts, as the catalog keeps it ([cleanBarcode]), or one a
  /// shop prints for itself.
  final ValueChanged<String> onCode;

  const ScanCamera({
    super.key,
    required this.isOn,
    required this.isReading,
    required this.onCode,
  });

  @override
  State<ScanCamera> createState() => _ScanCameraState();
}

class _ScanCameraState extends State<ScanCamera> {
  final _reader = CodeReader();
  late final AppLifecycleListener _lifecycle;
  Timer? _idle;
  bool _isAway = false;
  bool _isIdle = false;
  bool _isTorchOn = false;

  /// How many times the app came back: another camera each time.
  int _returns = 0;

  /// Null until the phone answers.
  PermissionStatus? _permission;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _isAway = true,
      onResume: _comeBack,
    );
    _ask();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The page above closed, among others
    _use();
  }

  @override
  void didUpdateWidget(ScanCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOn != oldWidget.isOn ||
        widget.isReading != oldWidget.isReading) {
      _use();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _idle?.cancel();
    super.dispose();
  }

  /// It is of use now: a minute more, and what was in front of it while it
  /// read nothing still is.
  void _use() {
    _isIdle = false;
    _reader.resume();
    _stayOn();
  }

  void _stayOn() {
    _idle?.cancel();
    _idle = Timer(
      const Duration(minutes: 1),
      () => setState(() => _isIdle = true),
    );
  }

  Future<void> _ask() async {
    final permission = await Permission.camera.request();
    if (mounted) setState(() => _permission = permission);
  }

  /// Refused for good, Android no longer asks: only its settings allow it.
  void _allow() {
    if (_permission!.isPermanentlyDenied) {
      openAppSettings();
      return;
    }
    setState(() => _permission = null);
    _ask();
  }

  Future<void> _comeBack() async {
    if (!_isAway) return;
    _isAway = false;
    // It may have been allowed in the phone's settings
    final permission = await Permission.camera.status;
    if (!mounted) return;
    setState(() {
      if (permission.isGranted) _permission = permission;
      _returns++;
      _use();
    });
  }

  void _read(List<String> codes) {
    if (!widget.isReading) return;
    _stayOn();
    final code = _reader.read(codes);
    if (code == null) return;
    HapticFeedback.mediumImpact();
    widget.onCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    final permission = _permission;
    final Widget content;
    if (permission != null && !permission.isGranted) {
      content = _Message(
        l10n.cameraRefused,
        action: FilledButton(
          onPressed: _allow,
          child: Text(l10n.allowCamera, textAlign: TextAlign.center),
        ),
      );
    } else if (_isIdle) {
      content = InkWell(
        onTap: () => setState(_use),
        child: _Message(l10n.tapToScanAgain),
      );
    } else if (permission != null && widget.isOn && isOnTop) {
      content = _LiveCamera(
        key: ValueKey(_returns),
        isReading: widget.isReading,
        isTorchOn: _isTorchOn,
        onTorch: (isOn) => _isTorchOn = isOn,
        onCodes: _read,
      );
    } else {
      content = const SizedBox.expand();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Material(
        color: Colors.black,
        child: SizedBox(height: 220, child: content),
      ),
    );
  }
}

/// The camera while it is on. Each time it goes on it is a new one, which
/// gives it back to the phone as it goes off.
class _LiveCamera extends StatefulWidget {
  final bool isReading;

  /// Whether it goes on with its lamp.
  final bool isTorchOn;
  final ValueChanged<bool> onTorch;

  /// What each picture shows, the nearest to the middle first.
  final ValueChanged<List<String>> onCodes;

  const _LiveCamera({
    super.key,
    required this.isReading,
    required this.isTorchOn,
    required this.onTorch,
    required this.onCodes,
  });

  @override
  State<_LiveCamera> createState() => _LiveCameraState();
}

class _LiveCameraState extends State<_LiveCamera> {
  late final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
    ],
    cameraResolution: const Size(1280, 720),
    torchEnabled: widget.isTorchOn,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Nothing is drawn while the app is away: this widget stays until it is
    // back
    _lifecycle = AppLifecycleListener(onHide: _controller.stop);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _read(BarcodeCapture picture) {
    final middle = picture.size.center(Offset.zero);
    final codes = [
      for (final barcode in picture.barcodes)
        if (_written(barcode) case final code?)
          (
            code: code,
            distance:
                ((barcode.corners.fold(Offset.zero, (sum, it) => sum + it) /
                            barcode.corners.length.toDouble()) -
                        middle)
                    .distanceSquared,
          ),
    ]..sort((a, b) => a.distance.compareTo(b.distance));
    widget.onCodes([for (final (:code, distance: _) in codes) code]);
  }

  /// One of 8 digits that begins with 0 is a shop's own when its bars say so:
  /// typed, the same digits are a short UPC-E.
  static String? _written(Barcode barcode) => switch (barcode) {
    Barcode(:final rawValue?, format: BarcodeFormat.ean8) => rawValue,
    Barcode(:final rawValue?) => cleanBarcode(rawValue),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, frame) => MobileScanner(
        controller: _controller,
        scanWindow: Offset.zero & frame.biggest,
        onDetect: _read,
        errorBuilder: (context, error) => _Message(l10n.cameraUnavailable),
        overlayBuilder: (context, _) {
          final torch = _controller.value.torchState;
          final isTorchOn = torch == TorchState.on;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (!widget.isReading)
                const ColoredBox(color: Colors.black54)
              else
                // The line to put across the bars
                Center(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              if (torch != TorchState.unavailable)
                Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: IconButton(
                    tooltip: l10n.torch,
                    isSelected: isTorchOn,
                    color: Colors.white,
                    icon: const Icon(Icons.flashlight_off_outlined),
                    selectedIcon: const Icon(Icons.flashlight_on),
                    onPressed: () {
                      widget.onTorch(!isTorchOn);
                      _controller.toggleTorch();
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// What the frame says while there is no picture in it.
class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message(this.text, {this.action});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.white),
        ),
        if (action case final action?) ...[const SizedBox(height: 12), action],
      ],
    ),
  );
}
