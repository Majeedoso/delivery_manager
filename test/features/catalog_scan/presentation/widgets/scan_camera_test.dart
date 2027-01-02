import 'package:delivery_manager/features/catalog_scan/presentation/widgets/scan_camera.dart';
import 'package:delivery_manager/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The camera of Scan mode: on while it is of use and off otherwise, reading
/// only what is in its frame, and saying what to do when it cannot be used.
void main() {
  final l10n = AppLocalizationsEn();
  const cola = '6134318001610';
  const semolina = '6130012345678';

  late ValueNotifier<({bool isOn, bool isReading})> asked;

  /// The page drawn again, with nothing new for the camera.
  late ValueNotifier<int> redraws;
  late List<String> codes;

  setUp(() {
    asked = ValueNotifier((isOn: true, isReading: true));
    redraws = ValueNotifier(0);
    codes = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) => pumpInPage(
    tester,
    ListenableBuilder(
      listenable: Listenable.merge([asked, redraws]),
      builder: (context, _) => ScanCamera(
        isOn: asked.value.isOn,
        isReading: asked.value.isReading,
        onCode: codes.add,
      ),
    ),
    locale: locale,
  );

  /// The camera held on [barcodes] for two pictures.
  Future<void> seeing(
    WidgetTester tester,
    List<(String, BarcodeFormat, double)> barcodes,
  ) async {
    for (var i = 0; i < 2; i++) {
      scanner.sees(barcodes);
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('opens by itself and gives the barcode it reads', (tester) async {
    await pump(tester);
    expect(permissions.requested, [Permission.camera]);
    expect(scanner.isRunning, isTrue);

    await seeing(tester, [(cola, BarcodeFormat.ean13, 640)]);

    expect(codes, [cola]);
  });

  testWidgets('takes the barcode nearest to the middle', (tester) async {
    await pump(tester);

    await seeing(tester, [
      (semolina, BarcodeFormat.ean13, 480),
      (cola, BarcodeFormat.ean13, 660),
    ]);

    expect(codes, [cola]);
  });

  testWidgets('writes a code in full, but for one of 8 digits that begins '
      'with 0: a shop prints that one for itself', (tester) async {
    await pump(tester);

    await seeing(tester, [('06543217', BarcodeFormat.upcE, 640)]);
    await seeing(tester, [('06543217', BarcodeFormat.ean8, 640)]);
    await seeing(tester, [('0065100004327', BarcodeFormat.ean13, 640)]);

    expect(codes, ['065100004327', '06543217', '065100004327']);
  });

  testWidgets('a code whose last digit is wrong is not one', (tester) async {
    await pump(tester);

    await seeing(tester, [('6134318001611', BarcodeFormat.ean13, 640)]);

    expect(codes, isEmpty);
  });

  testWidgets('reads only what is in its frame', (tester) async {
    await pump(tester);

    // 360 by 220 of a picture drawn 360 by 640
    expect(scanner.window!.left, 0);
    expect(scanner.window!.right, 1);
    expect(scanner.window!.top, closeTo(210 / 640, 0.001));
    expect(scanner.window!.bottom, closeTo(430 / 640, 0.001));
  });

  testWidgets('reads nothing while a product waits for its answer, nor the '
      'same one again right after it', (tester) async {
    await pump(tester);
    await seeing(tester, [(cola, BarcodeFormat.ean13, 640)]);

    asked.value = (isOn: true, isReading: false);
    await tester.pumpAndSettle();
    await seeing(tester, [(semolina, BarcodeFormat.ean13, 640)]);
    await tester.pump(const Duration(seconds: 20));
    expect(codes, [cola]);
    expect(scanner.isRunning, isTrue);

    asked.value = (isOn: true, isReading: true);
    await tester.pumpAndSettle();
    await seeing(tester, [(cola, BarcodeFormat.ean13, 640)]);
    expect(codes, [cola]);
    await seeing(tester, [(semolina, BarcodeFormat.ean13, 640)]);
    expect(codes, [cola, semolina]);
  });

  testWidgets('is off while another page is open, and comes back with its '
      'lamp', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip(l10n.torch));
    await tester.pumpAndSettle();
    expect(scanner.isTorchOn, isTrue);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);
    // Longer than the minute after which it goes off by itself
    await tester.pump(const Duration(minutes: 2));

    navigator.pop();
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isTrue);
    expect(scanner.isTorchOn, isTrue);

    await tester.tap(find.byTooltip(l10n.torch));
    await tester.pumpAndSettle();
    expect(scanner.isTorchOn, isFalse);
  });

  testWidgets('a phone without a lamp has no button for it', (tester) async {
    scanner.hasTorch = false;
    await pump(tester);

    expect(find.byTooltip(l10n.torch), findsNothing);
  });

  testWidgets('leaves the camera to the photo that is taken', (tester) async {
    await pump(tester);

    asked.value = (isOn: false, isReading: true);
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);
    // Between the camera and the frame of the photo, the app is back an instant
    leaveAndComeBack(tester);
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);

    asked.value = (isOn: true, isReading: true);
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isTrue);
  });

  testWidgets('is off while the app is away', (tester) async {
    await pump(tester);

    sendToBackground(tester);
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);

    bringBack(tester);
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isTrue);
  });

  testWidgets('goes off after a minute without use, until it is '
      'touched', (tester) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 50));
    await seeing(tester, [(cola, BarcodeFormat.ean13, 640)]);
    await tester.pump(const Duration(seconds: 50));
    expect(scanner.isRunning, isTrue);

    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isFalse);

    await tester.tap(find.text(l10n.tapToScanAgain));
    await tester.pumpAndSettle();
    expect(scanner.isRunning, isTrue);
    await seeing(tester, [(semolina, BarcodeFormat.ean13, 640)]);
    expect(codes, [cola, semolina]);
  });

  testWidgets('goes off all the same while the page counts what it '
      'sends', (tester) async {
    await pump(tester);

    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 25));
      redraws.value++;
    }
    await tester.pumpAndSettle();

    expect(scanner.isRunning, isFalse);
  });

  group('refused', () {
    setUp(
      () => permissions.statuses[Permission.camera] = PermissionStatus.denied,
    );

    testWidgets('says so and does not ask again by itself', (tester) async {
      await pump(tester);
      expect(find.text(l10n.cameraRefused), findsOneWidget);

      leaveAndComeBack(tester);
      await tester.pumpAndSettle();
      expect(permissions.requested, [Permission.camera]);
      expect(scanner.starts, 0);
    });

    testWidgets('opens once it is allowed', (tester) async {
      await pump(tester);
      permissions.dialogAnswers[Permission.camera] = PermissionStatus.granted;

      await tester.tap(find.text(l10n.allowCamera));
      await tester.pumpAndSettle();

      expect(scanner.isRunning, isTrue);
      expect(permissions.openedSettings, isFalse);
    });

    testWidgets('for good, opens the phone\'s settings, and the camera on the '
        'way back', (tester) async {
      permissions.statuses[Permission.camera] =
          PermissionStatus.permanentlyDenied;
      await pump(tester);

      await tester.tap(find.text(l10n.allowCamera));
      await tester.pumpAndSettle();
      expect(permissions.openedSettings, isTrue);
      expect(scanner.isRunning, isFalse);

      permissions.statuses[Permission.camera] = PermissionStatus.granted;
      leaveAndComeBack(tester);
      await tester.pumpAndSettle();
      expect(scanner.isRunning, isTrue);
    });
  });

  testWidgets('a phone whose camera cannot be opened says so, and tries again '
      'on the way back', (tester) async {
    scanner.error = MobileScannerErrorCode.genericError;
    await pump(tester);
    expect(find.text(l10n.cameraUnavailable), findsOneWidget);
    expect(find.text(l10n.allowCamera), findsNothing);

    scanner.error = null;
    sendToBackground(tester);
    await tester.pumpAndSettle();
    bringBack(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.cameraUnavailable), findsNothing);
    expect(scanner.isRunning, isTrue);
  });

  for (final language in ['ar', 'fr', 'en']) {
    testWidgets('its words are whole in $language', (tester) async {
      permissions.statuses[Permission.camera] = PermissionStatus.denied;
      await pump(tester, locale: Locale(language));

      expectWholeWords(tester);
      expectReadable(tester);
    });
  }
}
