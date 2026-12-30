import 'dart:async';

import 'package:delivery_manager/core/widgets/scan_barcode_button.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

/// The camera at the start of a barcode's field (the owner's ask, 2026-12-27).
/// The scanner itself is Google's, on the phone: here is what the app does
/// with its answer.
void main() {
  const scanner = MethodChannel('delivery/barcode');
  final en = lookupAppLocalizations(const Locale('en'));

  /// Shows the button, whose scanner answers [answer]; gives what was read.
  Future<List<String>> open(
    WidgetTester tester,
    Future<Object?> Function() answer, {
    Locale locale = const Locale('en'),
  }) async {
    final read = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(scanner, (
      call,
    ) {
      expect(call.method, 'scan');
      return answer();
    });
    await pumpPage(
      tester,
      Scaffold(body: ScanBarcodeButton.forField(onScanned: read.add)),
      locale: locale,
    );
    return read;
  }

  testWidgets('gives the digits it read', (tester) async {
    final read = await open(tester, () async => '6130012345678');
    await tester.tap(find.byTooltip(en.scanBarcode));
    await tester.pumpAndSettle();

    expect(read, ['6130012345678']);
  });

  testWidgets('closed without reading, changes nothing and says nothing', (
    tester,
  ) async {
    final read = await open(tester, () async => null);
    await tester.tap(find.byTooltip(en.scanBarcode));
    await tester.pumpAndSettle();

    expect(read, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('fr'), Locale('ar')]) {
    testWidgets('that cannot open says what to do, in ${locale.languageCode}', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(locale);
      final read = await open(
        tester,
        () => throw PlatformException(code: 'unavailable'),
        locale: locale,
      );
      await tester.tap(find.byTooltip(l10n.scanBarcode));
      await tester.pumpAndSettle();

      expect(read, isEmpty);
      expect(find.text(l10n.scannerUnavailable), findsOneWidget);
    });
  }

  testWidgets('two taps open one scanner', (tester) async {
    final digits = Completer<String>();
    var opened = 0;
    final read = await open(tester, () {
      opened++;
      return digits.future;
    });
    await tester.tap(find.byTooltip(en.scanBarcode));
    await tester.pump();
    await tester.tap(find.byTooltip(en.scanBarcode));
    digits.complete('96385074');
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(read, ['96385074']);
  });

  testWidgets('is on Android only', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final button = ScanBarcodeButton.forField(onScanned: (_) {});
    debugDefaultTargetPlatformOverride = null;

    expect(button, isNull);
  });
}
