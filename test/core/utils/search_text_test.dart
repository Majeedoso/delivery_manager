import 'package:delivery_manager/core/utils/search_text.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a search compares: a name is found however its letters are written.
void main() {
  for (final (typed, name) in const [
    ('EPICES', 'Épices'),
    ('oeufs', 'Lait, fromage et œufs'),
    ('boeuf', 'Bœuf et veau'),
    ('Gateaux', 'Gâteaux traditionnels'),
    ('الاحشاء', 'الأحشاء'),
    ('القهوه', 'القهوة والشاي'),
    ('الحلوي', 'الحلوى'),
    ('خُبْز', 'الخبز'),
    ('  sel ', 'Sel'),
  ]) {
    test('"$typed" finds "$name"', () {
      expect(searchText(name), contains(searchText(typed)));
    });
  }

  test('another word is not found', () {
    expect(searchText('Farines'), isNot(contains(searchText('sucre'))));
  });
}
