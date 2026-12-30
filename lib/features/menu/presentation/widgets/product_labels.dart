import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// "500 g", "1 kg", "1.5 kg".
String weightText(AppLocalizations l10n, int grams) => grams < 1000
    ? l10n.gramsAmount(grams)
    : l10n.kilogramsAmount(grams / 1000);

/// What a kilogram costs when [grams] cost [price]: "120 DZD per kg".
String kilogramPriceText(AppLocalizations l10n, int price, int grams) =>
    l10n.pricePerKg(price * 1000 ~/ grams, l10n.currency);

/// A product's price and what it pays for: "25 DZD · By the piece",
/// "240 DZD · 1 kg", "60 DZD · 500 g · 120 DZD per kg".
String productPriceText(AppLocalizations l10n, MenuItem product) {
  final grams = product.portionGrams;
  return [
    '${product.price} ${l10n.currency}',
    grams == null ? l10n.soldByPiece : weightText(l10n, grams),
    if (grams != null && grams != 1000)
      kilogramPriceText(l10n, product.price, grams),
    // A number is never cut from its unit
  ].map((part) => part.replaceAll(' ', '\u00A0')).join(' · ');
}
