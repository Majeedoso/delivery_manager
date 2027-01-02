import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// What one check says of its product.
String checkResultText(AppLocalizations l10n, CheckResult result) =>
    switch (result) {
      CheckResult.confirmed => l10n.checkConfirmed,
      CheckResult.corrected => l10n.checkCorrected,
      CheckResult.added => l10n.checkAdded,
      CheckResult.toFinish => l10n.productToFinish,
      CheckResult.removed => l10n.productRemoved,
    };

/// The same over their number.
String checkCountText(AppLocalizations l10n, CheckResult result) =>
    switch (result) {
      CheckResult.confirmed => l10n.resultConfirmed,
      CheckResult.corrected => l10n.resultCorrected,
      CheckResult.added => l10n.resultAdded,
      CheckResult.toFinish => l10n.productToFinish,
      CheckResult.removed => l10n.productRemoved,
    };

/// "Sep 30, 2026 10:12", in the app's language.
String checkTimeText(AppLocalizations l10n, DateTime time) =>
    DateFormat.yMMMd(l10n.localeName).add_Hm().format(time);

/// The name of a field of a product, by the server's.
String checkFieldText(AppLocalizations l10n, String field) => switch (field) {
  'image_url' => l10n.productPhoto,
  'name' => l10n.productName,
  'brand' => l10n.productBrand,
  'size' => l10n.productSize,
  'store_category_id' => l10n.storeCategory,
  'unit' => l10n.howItIsSold,
  'weight_grams' => l10n.productWeight,
  'barcode' => l10n.productBarcode,
  'name_ar' => l10n.nameInArabic,
  _ => field,
};

/// What a field says, or "—" for nothing.
String checkValueText(
  AppLocalizations l10n,
  String field,
  Object? value,
  List<StoreCategory> categories,
) => switch ((field, value)) {
  (_, null || '') => '—',
  ('unit', _) => switch (SaleUnit.of(value)) {
    SaleUnit.piece => l10n.soldByPiece,
    SaleUnit.kg => l10n.soldByWeight,
  },
  ('weight_grams', final int grams) => weightText(l10n, grams),
  ('store_category_id', _) =>
    categories
            .where((category) => category.id == value)
            .firstOrNull
            ?.nameIn(l10n.localeName) ??
        '—',
  _ => '$value',
};
