import 'dart:io';

import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a new product that is one the catalog has corrects it: its barcode and '
      'its photo are the new ones, and what was left empty stays as it '
      'was', () {
    const known = CatalogProduct(
      id: 812,
      status: ProductStatus.imported,
      name: 'Cola Amazone 1 L',
      nameAr: 'كولا أمازون',
      unit: SaleUnit.piece,
      weightGrams: 1000,
      barcode: '6134318001610',
      storeCategoryId: 12,
    );
    final photo = File('cola.jpg');
    final typed = CatalogDraft(
      name: 'Cola',
      brand: 'Amazone',
      size: '1 L',
      unit: SaleUnit.piece,
      barcode: '6130012345678',
      photo: photo,
    );

    expect(
      typed.onto(known),
      CatalogDraft(
        shown: known,
        name: 'Cola',
        brand: 'Amazone',
        size: '1 L',
        nameAr: 'كولا أمازون',
        unit: SaleUnit.piece,
        weightGrams: 1000,
        barcode: '6130012345678',
        storeCategoryId: 12,
        photo: photo,
      ),
    );
    // Without a barcode, it keeps the one it has; by weight, it has no weight
    final loose = const CatalogDraft(
      name: 'Cola',
      unit: SaleUnit.kg,
    ).onto(known);
    expect(loose.barcode, '6134318001610');
    expect(loose.weightGrams, isNull);
  });
}
