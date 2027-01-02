import 'dart:convert';
import 'dart:io';

import 'package:delivery_manager/core/utils/product_size.dart';
import 'package:flutter_test/flutter_test.dart';

/// The size printed on a package, and what it weighs. The cases are those of
/// the server's own script (jabaxi_backend/tests/Fixtures/product_sizes.json):
/// change them together.
void main() {
  final cases =
      jsonDecode(File('test/fixtures/product_sizes.json').readAsStringSync())
          as List;

  for (final size in cases) {
    test('"${size['typed']}": ${size['why']}', () {
      final read = readSize(size['typed'] as String);

      expect((read?.text, read?.grams), (size['size'], size['grams']));
    });
  }

  test('a size typed is written as the others, and other words stay', () {
    for (final (typed, kept) in const [
      (' 1.5l ', '1,5 L'),
      ('6X33CL', '6 x 33 cl'),
      ('400 g (4 x 100 g)', '400 g (4 x 100 g)'),
      ('Taille 3', 'Taille 3'),
      ('', ''),
    ]) {
      expect(writeSize(typed), kept, reason: typed);
    }
  });
}
