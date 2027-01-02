import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String productStatusText(AppLocalizations l10n, ProductStatus status) =>
    switch (status) {
      ProductStatus.imported => l10n.productNotVerified,
      ProductStatus.verified => l10n.productVerified,
      ProductStatus.toFinish => l10n.productToFinish,
      ProductStatus.removed => l10n.productRemoved,
    };

String productVerifiedText(AppLocalizations l10n, DateTime day) =>
    l10n.verifiedOn(DateFormat.yMMMd(l10n.localeName).format(day));

/// "500 g", "1.5 kg".
String weightText(AppLocalizations l10n, int grams) => grams < 1000
    ? '$grams ${l10n.gramsAbbr}'
    : '${NumberFormat('0.###', 'en').format(grams / 1000)} '
          '${l10n.kilogramsAbbr}';

String productLackText(AppLocalizations l10n, ProductLack lack) =>
    switch (lack) {
      ProductLack.photo => l10n.withoutPhoto,
      ProductLack.brand => l10n.withoutBrand,
      ProductLack.size => l10n.withoutSize,
    };

String productRemovalText(AppLocalizations l10n, ProductRemoval removal) =>
    switch (removal) {
      ProductRemoval.wrong => l10n.removalWrong,
      ProductRemoval.notSold => l10n.removalNotSold,
      ProductRemoval.duplicate => l10n.removalDuplicate,
    };

/// Where a product came from, by the server's name; `none` for one a person
/// typed.
String productSourceText(AppLocalizations l10n, String source) =>
    switch (source) {
      'openfoodfacts' => 'Open Food Facts',
      'openbeautyfacts' => 'Open Beauty Facts',
      'openproductsfacts' => 'Open Products Facts',
      'openpetfoodfacts' => 'Open Pet Food Facts',
      'stock' => l10n.stockList,
      'none' => l10n.typedByHand,
      _ => source,
    };
