import 'dart:convert';
import 'dart:io';

import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:flutter_test/flutter_test.dart';

/// A barcode as the catalog keeps it. The cases are the server's own
/// (jabaxi_backend/tests/Fixtures/barcodes.json): change them together.
void main() {
  final cases =
      jsonDecode(File('test/fixtures/barcodes.json').readAsStringSync())
          as Map<String, dynamic>;

  for (final code in cases['right'] as List) {
    test('${code['why']}: one product\'s barcode is written one way', () {
      expect(cleanBarcode(code['typed'] as String), code['clean']);
      expect(cleanBarcode(code['clean'] as String), code['clean']);
    });
  }

  for (final code in cases['wrong'] as List) {
    test('${code['why']}: refused', () {
      expect(cleanBarcode(code['typed'] as String), isNull);
    });
  }

  for (final code in cases['of_one_shop'] as List) {
    test('${code['why']}: a code one shop prints for itself', () {
      expect(isShopCode(cleanBarcode(code['typed'] as String)!), isTrue);
    });
  }

  test('a code that names the same product everywhere', () {
    for (final code in cases['of_everyone'] as List) {
      expect(isShopCode(code as String), isFalse, reason: code);
    }
  });
}
